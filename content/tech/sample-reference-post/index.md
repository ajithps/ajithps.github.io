---
title: "Sample Reference Post"
date: 2026-11-27T21:25:35+05:30
draft: false
description: "A kitchen-sink post showing every formatting feature this blog supports: headings, lists, tables, images, math and code."
tags: ["reference", "markdown"]
postid: "4e043b31-07ce-4134-8837-8f4c8b3668ba"
aliases:
  - /post/4e043b31-07ce-4134-8837-8f4c8b3668ba/
---

This post is a copy-and-paste reference. Everything here is **plain Markdown**, with no theme shortcodes, so it moves unchanged to another host or generator. Delete what you don't need and keep the front matter intact, especially `postid` and `aliases`, which give the post its permanent `/post/<guid>/` link.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.

## Writing basics

Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.

### Text formatting

You can write *italic*, **bold**, ***both***, ~~strikethrough~~ and `inline code`. A [link to the About page](/about/) is a normal Markdown link. Footnotes work too.[^1]

> A blockquote is good for a quote, a warning, or a short aside.
> It can span several lines.

Horizontal rule below:

---

### Lists

An unordered list:

- Lorem ipsum dolor sit amet
- Consectetur adipiscing elit
  - A nested item
  - Another nested item
- Sed do eiusmod tempor

An ordered list:

1. Install the tools
2. Write the post
3. Build and preview
4. Deploy

A task list:

- [x] Write the draft
- [x] Add code samples
- [ ] Proofread
- [ ] Publish

### A table

| Optimiser | Learning rate | Typical use          |
|-----------|--------------:|----------------------|
| SGD       |          0.01 | Simple baselines     |
| Adam      |         0.001 | Most deep learning   |
| AdamW     |         0.001 | Transformers         |

## Images

Keep every image in the post's own folder, next to `index.md`, and refer to it by file name. The image below lives at `content/tech/sample-reference-post/diagram.svg`:

![A simple three-step pipeline diagram](diagram.svg)

## Math

Math uses `\(...\)` for inline and `\[...\]` or `$$...$$` for display. Do **not** use single dollar signs, because `$5 and $10` would then be read as math.

Inline math with subscripts renders safely: let \(x_i\) be the \(i\)-th feature, \(w_{ij}\) a weight, and \(\hat{y} = \sigma(w^\top x + b)\) the prediction.

The softmax function, as display math:

\[
\mathrm{softmax}(z)_i = \frac{e^{z_i}}{\sum_{j=1}^{K} e^{z_j}}
\]

Cross-entropy loss, using the `$$` form:

$$
\mathcal{L}(\theta) = -\frac{1}{N} \sum_{n=1}^{N} \sum_{k=1}^{K} y_{nk} \log \hat{y}_{nk}
$$

Scaled dot-product attention, with a matrix:

\[
\mathrm{Attention}(Q, K, V) = \mathrm{softmax}\!\left(\frac{Q K^\top}{\sqrt{d_k}}\right) V
\]

A system of aligned equations:

\[
\begin{aligned}
\nabla_\theta \mathcal{L} &= \frac{1}{N} \sum_{n} \left( \hat{y}_n - y_n \right) x_n \\
\theta_{t+1} &= \theta_t - \eta \, \nabla_\theta \mathcal{L}
\end{aligned}
\]

## Code blocks

Always put a language after the opening fence so highlighting works.

### Python and PyTorch

A small classifier and training loop:

```python
import torch
import torch.nn as nn
import torch.nn.functional as F


class MLP(nn.Module):
    def __init__(self, d_in: int, d_hidden: int, d_out: int):
        super().__init__()
        self.fc1 = nn.Linear(d_in, d_hidden)
        self.fc2 = nn.Linear(d_hidden, d_out)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        return self.fc2(F.relu(self.fc1(x)))


model = MLP(d_in=784, d_hidden=256, d_out=10)
optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3)

for step, (x, y) in enumerate(loader):
    logits = model(x.flatten(1))
    loss = F.cross_entropy(logits, y)

    optimizer.zero_grad(set_to_none=True)
    loss.backward()
    optimizer.step()

    if step % 100 == 0:
        print(f"step {step:5d}  loss {loss.item():.4f}")
```

A custom attention layer, to show a longer block with comments:

```python
class SelfAttention(nn.Module):
    """Single-head scaled dot-product self-attention."""

    def __init__(self, d_model: int):
        super().__init__()
        self.qkv = nn.Linear(d_model, 3 * d_model, bias=False)
        self.scale = d_model ** -0.5

    def forward(self, x):                      # x: (batch, seq, d_model)
        q, k, v = self.qkv(x).chunk(3, dim=-1)
        scores = (q @ k.transpose(-2, -1)) * self.scale
        weights = scores.softmax(dim=-1)       # (batch, seq, seq)
        return weights @ v
```

### Shell

```bash
# Set up a Python environment and install PyTorch
python3 -m venv .venv
source .venv/bin/activate
pip install torch --index-url https://download.pytorch.org/whl/cpu

# Run a training script and keep the log
python train.py --epochs 10 --lr 1e-3 | tee train.log

# Count the lines that report a loss
grep -c "loss" train.log
```

### Config and data

YAML:

```yaml
params:
  ShowToc: true
  giscus:
    repo: example/blog
    category: Announcements
```

JSON:

```json
{
  "name": "sample",
  "tags": ["reference", "markdown"],
  "draft": true
}
```

### A diff

```diff
- title: "old title"
+ title: "new title"
  draft: false
```

### Plain text

A fence with no language is rendered as plain text, which suits logs and command output:

```text
step     0  loss 2.3041
step   100  loss 0.5127
step   200  loss 0.3310
```

## Putting it together

Nulla facilisi. Cras fermentum odio eu feugiat pretium nibh ipsum consequat. A short recap in a list:

1. Use headings in order: one `##` per section, `###` for subsections.
2. Put images in the post folder.
3. Use `\(...\)` and `\[...\]` for math.
4. Always name the language on a code fence.

### Conclusion

Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia curae. Curabitur sit amet mauris morbi in dui quis est pulvinar ullamcorper.

[^1]: Footnotes appear at the bottom of the post. This is the text of the first one.
