#!/usr/bin/env python3
import json
import os
import sys
DEFAULT_TOKEN_THRESHOLD = 180000
MIN_TOKEN_THRESHOLD = 60000
MAX_TOKEN_THRESHOLD = 800000
DEFAULT_STEP_COOLDOWN = 24
TAIL_READ_BYTES = 65536
def parse_clamped_int(raw_value, default_value, min_value, max_value):
    try:
        parsed = int(str(raw_value or "").strip())
    except ValueError:
        return default_value
    return min(max(parsed, min_value), max_value)
def read_latest_context_tokens(transcript_path):
    if not transcript_path or not os.path.isfile(transcript_path):
        return 0
    try:
        file_size = os.path.getsize(transcript_path)
        with open(transcript_path, "rb") as handle:
            if file_size > TAIL_READ_BYTES:
                handle.seek(-TAIL_READ_BYTES, os.SEEK_END)
            tail_bytes = handle.read()
    except OSError:
        return 0
    lines = tail_bytes.decode("utf-8", "replace").splitlines()
    for raw_line in reversed(lines):
        stripped = raw_line.strip()
        if not stripped or not stripped.startswith("{"):
            continue
        try:
            entry = json.loads(stripped)
        except Exception:
            continue
        if not isinstance(entry, dict):
            continue
        if entry.get("type") != "PLANNER_RESPONSE":
            continue
        input_tokens = int(entry.get("input_tokens") or 0)
        cache_read_tokens = int(entry.get("cache_read_tokens") or 0)
        if input_tokens > 0 or cache_read_tokens > 0:
            return input_tokens + cache_read_tokens
    return 0
def load_state(state_path):
    if not state_path or not os.path.isfile(state_path):
        return {}
    try:
        with open(state_path, "r", encoding="utf-8") as handle:
            data = json.load(handle)
        return data if isinstance(data, dict) else {}
    except Exception:
        return {}
def save_state_atomic(state_path, state_data):
    parent = os.path.dirname(state_path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    tmp_path = f"{state_path}.tmp.{os.getpid()}"
    with open(tmp_path, "w", encoding="utf-8") as handle:
        json.dump(state_data, handle, ensure_ascii=False)
    os.replace(tmp_path, state_path)
def evaluate_hook(payload):
    if not isinstance(payload, dict):
        return {}
    if int(payload.get("invocationNum") or 0) != 0:
        return {}
    conversation_id = str(payload.get("conversationId") or "").strip()
    transcript_path = str(payload.get("transcriptPath") or "").strip()
    artifact_dir = str(payload.get("artifactDirectoryPath") or "").strip()
    current_step = int(payload.get("initialNumSteps") or 0)
    if not conversation_id or not transcript_path:
        return {}
    threshold = parse_clamped_int(os.environ.get("AGY_AUTO_COMPACT_THRESHOLD", ""), DEFAULT_TOKEN_THRESHOLD, MIN_TOKEN_THRESHOLD, MAX_TOKEN_THRESHOLD)
    step_cooldown = parse_clamped_int(os.environ.get("AGY_AUTO_COMPACT_STEP_COOLDOWN", ""), DEFAULT_STEP_COOLDOWN, 4, 200)
    context_tokens = read_latest_context_tokens(transcript_path)
    state_path = os.path.join(artifact_dir, "scratch", ".auto_compact_state.json") if artifact_dir else ""
    all_state = load_state(state_path) if state_path else {}
    conv_state = all_state.get(conversation_id) if isinstance(all_state.get(conversation_id), dict) else {}
    last_tokens = int(conv_state.get("last_tokens") or 0)
    if context_tokens < threshold:
        if state_path and last_tokens > 0 and context_tokens <= int(last_tokens * 0.6):
            all_state.pop(conversation_id, None)
            save_state_atomic(state_path, all_state)
        return {}
    current_bucket = context_tokens // threshold
    last_bucket = int(conv_state.get("last_bucket") or 0)
    last_step = int(conv_state.get("last_step") or 0)
    compacted_recently = last_tokens > 0 and context_tokens <= int(last_tokens * 0.6)
    if not compacted_recently and current_bucket <= last_bucket and (current_step - last_step) < step_cooldown:
        return {}
    if state_path:
        all_state[conversation_id] = {
            "last_bucket": current_bucket,
            "last_step": current_step,
            "last_tokens": context_tokens,
        }
        if len(all_state) > 32:
            oldest_key = next(iter(all_state))
            if oldest_key != conversation_id:
                all_state.pop(oldest_key, None)
        save_state_atomic(state_path, all_state)
    approx_k = max(1, context_tokens // 1000)
    reminder = (
        f"[auto-compact] Context usage reached ~{approx_k}k tokens (step {current_step}). "
        "Follow the auto-compact skill: update ./MEMORY.md in place before concluding this turn, "
        "compact idle threads if needed ('agy conversations compact --yes'), and recommend a tailored "
        "'/compact <focus>' command at the end of your reply."
    )
    return {
        "injectSteps": [
            {
                "systemMessage": {
                    "systemMessage": reminder,
                }
            }
        ],
        "terminationBehavior": "",
    }
def main():
    try:
        raw = sys.stdin.read()
        payload = json.loads(raw) if raw.strip() else {}
        result = evaluate_hook(payload)
    except Exception:
        result = {}
    sys.stdout.write(json.dumps(result, ensure_ascii=False))
    return 0
if __name__ == "__main__":
    sys.exit(main())