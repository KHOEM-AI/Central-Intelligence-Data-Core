"""Synthetic dataset. Replace with your own torch.utils.data.Dataset."""
import torch
from torch.utils.data import Dataset


class SyntheticDataset(Dataset):
    def __init__(self, samples: int, input_dim: int, seed: int = 0) -> None:
        gen = torch.Generator().manual_seed(seed)
        self.x = torch.randn(samples, input_dim, generator=gen)
        self.y = (self.x.sum(dim=1) > 0).long()

    def __len__(self) -> int:
        return len(self.x)

    def __getitem__(self, idx: int):
        return self.x[idx], self.y[idx]
