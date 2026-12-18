# Щоб запустити: 1. sudo systemctl start docker
# 2. docker run -d --name qdrant -p 6333:6333 -p 6334:6334 qdrant/qdrant

import json
from qdrant_client import QdrantClient, models
from sentence_transformers import SentenceTransformer


# 1. Підключення до локального Qdrant та завантаження моделі ембеддінгів
client = QdrantClient("http://localhost:6333")
model = SentenceTransformer("intfloat/multilingual-e5-small")

# Підкачаємо файл з документами
with open("support_kb.json", "r", encoding="utf-8") as f:
    docs = json.load(f)

# 2. Створення колекції з косинусною метрикою
if client.collection_exists("support_kb"):
    client.delete_collection("support_kb")

client.create_collection(
    collection_name="support_kb",
    vectors_config=models.VectorParams(size=384, distance=models.Distance.COSINE),
)

# Префікс "passage: " потрібен для максимальної точності моделі multilingual-e5
texts = [f"passage: {d['title']}. {d['content']}" for d in docs]
vectors = model.encode(texts, normalize_embeddings=True)

client.upsert(
    collection_name="support_kb",
    points=[
        models.PointStruct(id=d["id"], vector=vec.tolist(), payload=d)
        for d, vec in zip(docs, vectors)
    ],
)

# 4. Пошук із pre-filtering
query_text = "Не можу оплатити готель у Варшаві, гроші не списуються, хоча на картці вони є"
query_vec = model.encode(f"query: {query_text}", normalize_embeddings=True).tolist()
hits = client.query_points(
    collection_name="support_kb",
    query=query_vec,
    limit=3,
    query_filter=models.Filter(
        must=[
            models.FieldCondition(key="department", match=models.MatchValue(value="cards")),
            models.FieldCondition(key="is_active", match=models.MatchValue(value=True)),
        ]
    ),
)

print(f'\nQuery: "{query_text}"')
print('Filter: department == "cards" AND is_active == True')
print("-" * 60)
for rank, pt in enumerate(hits.points, 1):
    print(f"Top-{rank} | score: {pt.score:.2f} | id={pt.id} | {pt.payload['title']}")