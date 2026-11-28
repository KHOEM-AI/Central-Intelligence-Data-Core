"""Training entry point: python train.py [config.yaml]"""
import sys

import torch
import yaml
from torch import nn
from torch.utils.data import DataLoader

from dataset import SyntheticDataset
from model import MLP


def train(cfg: dict) -> float:
    torch.manual_seed(cfg["seed"])
    data = SyntheticDataset(cfg["samples"], cfg["input_dim"], cfg["seed"])
    loader = DataLoader(data, batch_size=cfg["batch_size"], shuffle=True)
    model = MLP(cfg["input_dim"], cfg["hidden_dim"], cfg["num_classes"])
    optimizer = torch.optim.SGD(model.parameters(), lr=cfg["learning_rate"])
    loss_fn = nn.CrossEntropyLoss()

    last = 0.0
    for epoch in range(cfg["epochs"]):
        total = 0.0
        for x, y in loader:
            optimizer.zero_grad()
            loss = loss_fn(model(x), y)
            loss.backward()
            optimizer.step()
            total += loss.item() * len(x)
        last = total / len(data)
        print(f"epoch {epoch + 1}/{cfg['epochs']} loss={last:.4f}")
    return last


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else "config.yaml"
    with open(path, encoding="utf-8") as fh:
        train(yaml.safe_load(fh))
