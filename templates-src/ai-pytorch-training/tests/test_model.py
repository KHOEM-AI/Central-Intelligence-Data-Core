import torch

from model import MLP


def test_forward_shape():
    model = MLP(8, 16, 2)
    out = model(torch.randn(4, 8))
    assert out.shape == (4, 2)
