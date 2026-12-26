"""transcription.py - Strutture comuni e accesso al motore di trascrizione.

SubScrivo usa il runtime nativo transcribe.cpp (ggml) con modelli GGUF:

* **Standard** - Parakeet Ultra, incluso nel pacchetto (veloce, 25 lingue);
* **Alta qualita'** - Cohere Transcribe 2.0, da scaricare a parte con
  ``Scarica-Alta-Qualita.cmd`` (piu' preciso, circa 2,5 volte piu' lento,
  14 lingue).

Questo modulo espone i tipi condivisi (parole, frasi), l'elenco dei modelli,
i loro percorsi e la factory del motore.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable

from . import portable

# Callback: (frazione 0..1, dettaglio testuale, secondi elaborati)
ProgressFn = Callable[[float, str, float], None]


@dataclass(frozen=True)
class ModelInfo:
    key: str
    filename: str
    label: str
    description: str
    # True = incluso nel pacchetto; False = da scaricare a parte
    bundled: bool


MODELS: dict[str, ModelInfo] = {
    "standard": ModelInfo(
        key="standard",
        filename="parakeet-ultra-Q8_0.gguf",
        label="Standard - Parakeet Ultra",
        description="Veloce, 25 lingue europee. Incluso nel pacchetto.",
        bundled=True,
    ),
    "hq": ModelInfo(
        key="hq",
        filename="cohere-transcribe-2.0-Q8_0.gguf",
        label="Alta qualita' - Cohere Transcribe 2.0",
        description=(
            "Piu' preciso con dizione imperfetta, circa 2,5 volte piu' lento, "
            "14 lingue (italiano incluso). Da scaricare a parte (2,35 GB) con "
            "Scarica-Alta-Qualita.cmd."
        ),
        bundled=False,
    ),
}
DEFAULT_MODEL_KEY = "standard"
DOWNLOAD_SCRIPT = "Scarica-Alta-Qualita.cmd"

# Modello incluso nel pacchetto (compatibilita' con script e test esistenti).
MODEL_FILENAME = MODELS[DEFAULT_MODEL_KEY].filename
MODEL_LABEL = MODELS[DEFAULT_MODEL_KEY].label


def model_info(key: str) -> ModelInfo:
    """Informazioni sul modello; chiavi sconosciute -> modello standard."""
    return MODELS.get(key) or MODELS[DEFAULT_MODEL_KEY]


def label_for_file(filename: str) -> str:
    for info in MODELS.values():
        if info.filename == filename:
            return info.label
    return filename


class TranscriptionError(RuntimeError):
    pass


@dataclass
class Word:
    start: float
    end: float
    text: str


@dataclass
class Utterance:
    start: float
    end: float
    text: str
    words: list[Word] = field(default_factory=list)
    speaker: str = "UNKNOWN"


def model_path(name: str = MODEL_FILENAME) -> Path:
    """Percorso del modello GGUF nella cartella portabile."""
    return portable.GGUF_MODELS_DIR / name


def model_available(name: str = MODEL_FILENAME) -> bool:
    """True se il modello indicato e' presente ed e' un file non vuoto."""
    path = model_path(name)
    try:
        return path.is_file() and path.stat().st_size > 0
    except OSError:
        return False


def available_models() -> list[str]:
    """Elenca i file GGUF presenti in models/gguf."""
    directory = portable.GGUF_MODELS_DIR
    if not directory.exists():
        return []
    return sorted(p.name for p in directory.glob("*.gguf"))


def create_transcriber(
    model_name: str = MODEL_FILENAME,
    cpu_threads: int = 0,
    backend: str = "cpu",
):
    """Crea il motore di trascrizione (sempre transcribe.cpp + GGUF)."""
    from .transcribe_cpp import TranscribeCppEngine

    return TranscribeCppEngine(
        model_name, cpu_threads=cpu_threads, backend=backend
    )
