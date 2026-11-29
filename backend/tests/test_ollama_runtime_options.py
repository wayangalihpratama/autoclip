import os
import unittest
from unittest.mock import patch

from backend.core import llm_providers


class TestOllamaRuntimeOptions(unittest.TestCase):
    def test_ollama_runtime_chat_kwargs_local_url(self):
        req = {"model": "qwen2.5-coder:7b", "messages": [{"role": "user", "content": "hi"}]}
        guarded = llm_providers._ollama_runtime_chat_kwargs("http://127.0.0.1:11434/v1", req)

        extra = guarded.get("extra_body", {})
        self.assertIn("options", extra)
        options = extra["options"]
        self.assertEqual(options.get("num_ctx"), 16384)
        self.assertIsInstance(options.get("num_thread"), int)
        self.assertGreaterEqual(options["num_thread"], 1)
        self.assertEqual(extra.get("keep_alive"), "2m")

    def test_ollama_runtime_chat_kwargs_custom_env(self):
        with patch.dict(os.environ, {
            "AUTOCLIP_OLLAMA_NUM_CTX": "8192",
            "AUTOCLIP_OLLAMA_NUM_THREAD": "4",
            "AUTOCLIP_OLLAMA_KEEP_ALIVE": "1m",
        }):
            req = {"model": "qwen2.5:3b", "messages": [{"role": "user", "content": "hi"}]}
            guarded = llm_providers._ollama_runtime_chat_kwargs("http://localhost:11434/v1", req)

            extra = guarded.get("extra_body", {})
            self.assertEqual(extra["options"]["num_ctx"], 8192)
            self.assertEqual(extra["options"]["num_thread"], 4)
            self.assertEqual(extra["keep_alive"], "1m")

    def test_ollama_runtime_chat_kwargs_preserves_existing_extra_body(self):
        req = {
            "model": "qwen3.5:4b",
            "messages": [{"role": "user", "content": "hi"}],
            "extra_body": {"think": False, "custom_key": "val"},
        }
        guarded = llm_providers._ollama_runtime_chat_kwargs("http://127.0.0.1:11434/v1", req)

        extra = guarded.get("extra_body", {})
        self.assertFalse(extra["think"])
        self.assertEqual(extra["custom_key"], "val")
        self.assertEqual(extra["options"]["num_ctx"], 16384)
        self.assertEqual(extra["keep_alive"], "2m")

    def test_ollama_runtime_chat_kwargs_non_local_ignored(self):
        req = {"model": "gpt-4o", "messages": [{"role": "user", "content": "hi"}]}
        result = llm_providers._ollama_runtime_chat_kwargs("https://api.openai.com/v1", req)
        self.assertEqual(result, req)
        self.assertNotIn("extra_body", result)

    def test_strip_ollama_extra_body(self):
        req = {
            "model": "qwen2.5:7b",
            "messages": [{"role": "user", "content": "hi"}],
            "extra_body": {
                "options": {"num_ctx": 16384, "num_thread": 4},
                "keep_alive": "2m",
                "other": 123,
            },
        }
        stripped = llm_providers._strip_ollama_extra_body(req)
        self.assertIsNotNone(stripped)
        self.assertNotIn("options", stripped["extra_body"])
        self.assertNotIn("keep_alive", stripped["extra_body"])
        self.assertEqual(stripped["extra_body"]["other"], 123)


if __name__ == "__main__":
    unittest.main()
