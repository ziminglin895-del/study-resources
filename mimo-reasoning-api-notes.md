# 小米 MiMo 推理模型 API 接入笔记

> 接入小米 MiMo-V2.5 推理模型（OpenAI 兼容接口）的踩坑与兼容要点。
> 适用：任何使用**推理模型（reasoning model）**做 OpenAI 兼容调用的开发者。

---

## 基本信息

| 项 | 值 |
|---|---|
| API Base | `https://token-plan-cn.xiaomimimo.com/v1` |
| 模型名 | **`mimo-v2.5`**（必须小写） |
| 协议 | OpenAI 兼容（`/chat/completions`） |

> 注意：模型名写 `MiMo-V2.5` 会 400 报错——大小写敏感。

## 核心兼容点

### 1. 思考过程与最终回复分字段

推理模型会把思考过程放在 `reasoning_content`，最终回复放在 `content`：

```
response.choices[0].message.content            # 最终回复
response.choices[0].message.reasoning_content  # 思考过程
```

**只读 `content` 就够了**；`reasoning_content` 是过程，一般不展示给终端用户。

### 2. max_tokens 太小 → content 可能为空

当 `max_tokens` 设得太小，模型还没写完回复就被截断，此时 `content` 可能为空，思考过程卡在 `reasoning_content`。

**解决方案：**
- `max_tokens` 至少设 1024+
- 读取逻辑：**优先读 `content`，`content` 为空时 fallback 到 `reasoning_content`**

```python
msg = resp.choices[0].message
text = msg.content or msg.reasoning_content or ""
```

### 3. 必须显式禁用 markdown

模型默认可能在输出里带 `**`、`##`、`- ` 等 markdown 符号。**在 system prompt 里明确写"禁止 markdown 格式"**，且仍然要在后处理里 strip 掉残留格式符号（双保险）。

## 完整最小示例

```python
import requests

resp = requests.post(
    "https://token-plan-cn.xiaomimimo.com/v1/chat/completions",
    headers={"Authorization": f"Bearer {API_KEY}"},
    json={
        "model": "mimo-v2.5",
        "messages": [
            {"role": "system", "content": "你是助手。禁止使用markdown格式，用纯文本回答。"},
            {"role": "user", "content": "你好"},
        ],
        "max_tokens": 1024,
    },
)
msg = resp.json()["choices"][0]["message"]
print(msg.get("content") or msg.get("reasoning_content"))
```

## 踩坑清单

- [ ] 模型名小写：`mimo-v2.5`（大写 400）
- [ ] `max_tokens ≥ 1024`，防止 content 为空
- [ ] `content` 为空时 fallback `reasoning_content`
- [ ] system prompt 禁 markdown + 后处理 strip 双保险
