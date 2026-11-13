# FasterLivePortrait on RTX 50-series (Blackwell, sm_120)

Ported 2026-11-13 for the Avatara project. Upstream commit: 8aad360 (2025-06-29).

## Stack
- Python 3.11 in `.venv` (created with uv); torch 2.11.0+cu128; tensorrt-cu12 10.16.1.11 (pip)
- CUDA Toolkit 12.9 (compiler only, used to build the plugin; installed without the bundled driver)
- TensorRT 10.16 SDK headers and libs: `F:\avatara\deps\TensorRT-10.16.1.11`
- Plugin source: `F:\avatara\deps\grid-sample3d-trt-plugin`. Build with `build_windows.bat <TensorRT_ROOT>`.
  It needs VS 2022 Build Tools, because CUDA 12.9's nvcc crashes on VS 2026 headers. Built for sm_86/89/120, with static cudart.
- ffmpeg is installed with winget (Gyan.FFmpeg). `avatara_camera.bat` adds it to PATH.

## Code changes
- `scripts/onnx2trt.py`: TensorRT 10 API (`set_memory_pool_limit`, `build_serialized_network`, no EXPLICIT_BATCH / STRICT_TYPES / max_batch_size)
- `src/models/predictor.py`: `engine.get_tensor_name(idx)` instead of `engine[idx]`
- `src/models/motion_extractor_model.py`: outputs are read by name. TRT 10 keeps ONNX order, so the old TRT 8 positional unpack caused "no face" errors.
- `src/models/face_analysis_model.py`: falls back to a local `Face` class when insightface isn't installed
- `run.py`: uses ffmpeg from PATH when the bundled third_party copy is absent

## Not ported
- Animal models (XPose needs MultiScaleDeformableAttention compiled)
- `configs/*_mp_infer.yaml`: the installed mediapipe 1.2.3 has no `mp.solutions`
- JoyVASA, Kokoro and the web UI were not tested

## Rebuild the engines (only after changing TensorRT, the GPU or the plugin)
```
.venv\Scripts\python.exe scripts\onnx2trt.py -o checkpoints\liveportrait_onnx\<model>.onnx [-p fp32]
```
Build motion_extractor with `-p fp32`; build the rest at fp16 (the default).

## Measured on the RTX 5070 (goblin.png, driving video d14.mp4)
- About 21 ms per frame for the face crop, about 25 ms with paste-back onto a 1666x2212 painting. 1.6 GB of VRAM.

## Live use
`avatara_camera.bat F:\avatara\portraits\goblin.png --paste_back`
