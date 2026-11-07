import json

with open(r"C:\Users\nicol\.gemini\antigravity-cli\brain\ce55e1e4-f99c-40ea-b2f6-3aa497a5ab26\.system_generated\logs\transcript.jsonl", "r", encoding="utf-8") as f:
    for line in f:
        obj = json.loads(line)
        content = obj.get("content", "")
        tool_calls = str(obj.get("tool_calls", ""))
        if "SPRITE0.BIN" in content or "SPRITE0.BIN" in tool_calls:
            print(f"Step {obj.get('step_index')}, Type: {obj.get('type')}")
            if "write_file" in tool_calls or "edit_file" in tool_calls:
                print("Tool call write/edit:")
                print(tool_calls[:1000])
            elif len(content) > 0 and ("def " in content or "SPRITE" in content):
                print(content[:500])
            print("="*40)
