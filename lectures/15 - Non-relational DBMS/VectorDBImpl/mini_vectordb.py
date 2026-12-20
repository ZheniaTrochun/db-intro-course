import json
import numpy as np


class MiniVectorDB:
    def __init__(self, dim: int):
        self.dim = dim
        self.vectors = np.empty((0, dim), dtype=np.float32)
        self.payloads: list[dict] = []
        self.q_vectors: np.ndarray | None = None
        self.q_scale: float = 1.0

    def add(self, vector: np.ndarray, payload: dict):
        v = np.asarray(vector, dtype=np.float32)
        v = v / (np.linalg.norm(v) + 1e-10)
        self.vectors = np.vstack([self.vectors, v])
        self.payloads.append(dict(payload))

    def add_batch(self, vectors: np.ndarray, payloads: list[dict]):
        v = np.asarray(vectors, dtype=np.float32)
        norms = np.linalg.norm(v, axis=1, keepdims=True) + 1e-10
        v = v / norms
        self.vectors = v if len(self.vectors) == 0 else np.vstack([self.vectors, v])
        self.payloads.extend(dict(p) for p in payloads)

    def delete(self, idx: int):
        self.payloads[idx]["_deleted"] = True

    def quantize_int8(self):
        # Стиснення float32 (4 байти) в int8 (1 байт)
        self.q_scale = float(np.max(np.abs(self.vectors))) / 127.0
        self.q_vectors = np.round(self.vectors / self.q_scale).astype(np.int8)

    def search(self, query: np.ndarray, top_k: int = 3, filter_fn=None, use_int8: bool = False):
        q = np.asarray(query, dtype=np.float32)
        q = q / (np.linalg.norm(q) + 1e-10)

        if filter_fn is None and not any(p.get("_deleted") for p in self.payloads):
            idx = None
            mat = self.q_vectors if use_int8 else self.vectors
        else:
            idx = [
                i for i, p in enumerate(self.payloads)
                if not p.get("_deleted") and (filter_fn is None or filter_fn(p))
            ]
            if not idx:
                return []
            mat = (self.q_vectors if use_int8 else self.vectors)[idx]

        scores = (mat.astype(np.float32) @ q) * self.q_scale if use_int8 else (mat @ q)

        k = min(top_k, len(scores))
        if k < len(scores):
            top = np.argpartition(scores, -k)[-k:]
            top = top[np.argsort(scores[top])[::-1]]
        else:
            top = np.argsort(scores)[::-1]

        return [
            (self.payloads[i if idx is None else idx[i]], float(scores[i]))
            for i in top
        ]

    def save(self, prefix: str):
        np.savez(f"{prefix}.npz", vectors=self.vectors)
        with open(f"{prefix}.json", "w", encoding="utf-8") as f:
            json.dump(self.payloads, f, ensure_ascii=False, indent=2)

    @classmethod
    def load(cls, prefix: str) -> "MiniVectorDB":
        data = np.load(f"{prefix}.npz")["vectors"]
        with open(f"{prefix}.json", "r", encoding="utf-8") as f:
            payloads = json.load(f)
        db = cls(dim=data.shape[1])
        db.vectors = data
        db.payloads = payloads
        return db