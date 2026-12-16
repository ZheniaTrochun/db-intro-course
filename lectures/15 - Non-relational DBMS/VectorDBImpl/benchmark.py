import time
import numpy as np
from qdrant_client import QdrantClient, models
from mini_vectordb import MiniVectorDB

N = 100_000
DIM = 384
TOP_K = 10
N_QUERIES = 30

print(f"Генеруємо {N:,} векторів розмірності {DIM}...")
rng = np.random.default_rng(42)
vectors = rng.standard_normal((N, DIM), dtype=np.float32)
vectors /= np.linalg.norm(vectors, axis=1, keepdims=True)

queries = rng.standard_normal((N_QUERIES, DIM), dtype=np.float32)
queries /= np.linalg.norm(queries, axis=1, keepdims=True)

# 1. Python for-цикл (міряємо на 1 запиті, бо це довго)
py_vecs = vectors.tolist()
py_q = queries[0].tolist()
t0 = time.perf_counter()
scores_py = [sum(a * b for a, b in zip(v, py_q)) for v in py_vecs]
_ = sorted(range(N), key=lambda i: scores_py[i], reverse=True)[:TOP_K]
t_python = (time.perf_counter() - t0) * 1000
print(f"[1] Python for-loop:        {t_python:8.2f} мс")

# 2. MiniVectorDB (NumPy float32)
db = MiniVectorDB(DIM)
db.add_batch(vectors, [{"id": i} for i in range(N)])
_ = db.search(queries[0], top_k=TOP_K)  # прогрів

ground_truth = []
t0 = time.perf_counter()
for q in queries:
    res = db.search(q, top_k=TOP_K)
    ground_truth.append({p["id"] for p, _ in res})
t_numpy = (time.perf_counter() - t0) * 1000 / N_QUERIES
ram_f32 = db.vectors.nbytes / (1024 ** 2)
print(f"[2] MiniVectorDB (float32): {t_numpy:8.2f} мс | RAM: {ram_f32:.1f} МБ | прискорення: {t_python / t_numpy:.1f}x")

# 3. MiniVectorDB (int8 квантування)
db.quantize_int8()
ram_i8 = db.q_vectors.nbytes / (1024 ** 2)
recalls_i8 = []
t0 = time.perf_counter()
for q, gt in zip(queries, ground_truth):
    res = db.search(q, top_k=TOP_K, use_int8=True)
    found = {p["id"] for p, _ in res}
    recalls_i8.append(len(found & gt) / TOP_K)
t_int8 = (time.perf_counter() - t0) * 1000 / N_QUERIES
print(f"[3] MiniVectorDB (int8):    {t_int8:8.2f} мс | RAM: {ram_i8:.1f} МБ ({ram_f32/ram_i8:.1f}x менше) | Recall@10: {np.mean(recalls_i8)*100:.1f}%")

# 4. Qdrant (Docker + HNSW)
client = QdrantClient(host="localhost", port=6333, grpc_port=6334, prefer_grpc=True)
col = "bench_100k"
if client.collection_exists(col):
    client.delete_collection(col)

client.create_collection(
    collection_name=col,
    vectors_config=models.VectorParams(size=DIM, distance=models.Distance.COSINE),
)

print("Завантажуємо 100 000 векторів у Qdrant...")
batch_size = 2500
for start in range(0, N, batch_size):
    end = min(start + batch_size, N)
    client.upsert(
        collection_name=col,
        points=models.Batch(
            ids=list(range(start, end)),
            vectors=vectors[start:end].tolist(),
        ),
        wait=(end == N),
    )

# Чекаємо завершення побудови HNSW-індексу
while client.get_collection(col).status != models.CollectionStatus.GREEN:
    time.sleep(0.5)

_ = client.query_points(col, query=queries[0].tolist(), limit=TOP_K)  # прогрів

recalls_q = []
t0 = time.perf_counter()
for q, gt in zip(queries, ground_truth):
    res = client.query_points(col, query=q.tolist(), limit=TOP_K)
    found = {pt.id for pt in res.points}
    recalls_q.append(len(found & gt) / TOP_K)
t_qdrant = (time.perf_counter() - t0) * 1000 / N_QUERIES
print(f"[4] Qdrant (HNSW):          {t_qdrant:8.2f} мс | Recall@10: {np.mean(recalls_q)*100:.1f}% | прискорення: {t_python / t_qdrant:.1f}x")