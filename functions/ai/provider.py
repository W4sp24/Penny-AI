"""AI provider behind a small interface, so the model service can be swapped."""
import base64
import os
from abc import ABC, abstractmethod
from typing import Optional

import openai
from firebase_functions import https_fn


class AIProvider(ABC):
    @abstractmethod
    def complete(self, system_prompt: str, user_text: str,
                 image_bytes: Optional[bytes] = None) -> str:
        """Returns the model's raw text reply."""


class OpenRouterProvider(AIProvider):
    BASE_URL = "https://openrouter.ai/api/v1"

    def __init__(self, api_key: str, model: str):
        self._client = openai.OpenAI(base_url=self.BASE_URL, api_key=api_key, timeout=30)
        self._model = model

    def complete(self, system_prompt, user_text, image_bytes=None):
        content = [{"type": "text", "text": user_text}]
        if image_bytes:
            b64 = base64.b64encode(image_bytes).decode()
            content.append({"type": "image_url",
                            "image_url": {"url": f"data:image/jpeg;base64,{b64}"}})
        try:
            response = self._client.chat.completions.create(
                model=self._model,
                messages=[{"role": "system", "content": system_prompt},
                          {"role": "user", "content": content}],
                response_format={"type": "json_object"},
                temperature=0,
            )
        except openai.OpenAIError:
            # The app maps "unavailable" to "Needs an internet connection."
            raise https_fn.HttpsError(https_fn.FunctionsErrorCode.UNAVAILABLE,
                                      "AI service unavailable.")
        return response.choices[0].message.content or ""


def get_provider() -> AIProvider:
    """Builds the provider from functions/.env and functions/.secret.local."""
    name = os.environ.get("AI_PROVIDER", "openrouter")
    if name != "openrouter":
        raise ValueError(f"Unknown AI_PROVIDER: {name}")
    return OpenRouterProvider(
        api_key=os.environ["OPENROUTER_API_KEY"],
        model=os.environ.get("OPENROUTER_MODEL", "google/gemini-2.5-flash"),
    )
