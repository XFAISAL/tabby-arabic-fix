<div align="center">

# 🇸🇦 Tabby Arabic Fix | إصلاح العربي في Tabby

### Fix Arabic text rendering in Tabby Terminal

**Before** ❌ `م ل ا ع ل ا ب ا ب ح ر م`  →  **After** ✅ `مرحبا بالعالم`

</div>

---

## المشكلة | The Problem

[Tabby Terminal](https://tabby.sh/) uses [xterm.js](https://xtermjs.org/) which renders each character individually in a grid cell using WebGL/Canvas. This breaks Arabic text because:

- **Letters appear disconnected** — Arabic letters must connect based on position (initial, medial, final)
- **Text is reversed** — Arabic is RTL (right-to-left) but xterm.js renders LTR

This is a [known issue](https://github.com/xtermjs/xterm.js/issues/701) open since **2017** with no official fix.

---

## المشكلة بالعربي

[Tabby Terminal](https://tabby.sh/) يستخدم [xterm.js](https://xtermjs.org/) اللي يرسم كل حرف لحاله في خانة مستقلة باستخدام WebGL/Canvas. هذا يخرب النص العربي لأن:

- **الحروف تطلع مقطّعة** — الحروف العربية لازم تتصل حسب موقعها (بداية، وسط، نهاية)
- **النص معكوس** — العربي من اليمين لليسار بس xterm.js يرسم من اليسار لليمين

هذي [مشكلة معروفة](https://github.com/xtermjs/xterm.js/issues/701) مفتوحة من **2017** بدون حل رسمي.

---

## الحل | The Solution

Force Tabby to use the **DOM renderer** instead of WebGL/Canvas. The DOM renderer lets the browser's built-in text shaping engine handle Arabic letter joining — the same fix that works in VS Code with `"terminal.integrated.gpuAcceleration": "off"`.

The patch disables WebGL and Canvas addon loading, so xterm.js falls back to its default DOM renderer.

---

## التثبيت | Installation

### Quick Install (One Command)

```bash
curl -fsSL https://raw.githubusercontent.com/XFAISAL/tabby-arabic-fix/main/fix-tabby-arabic.sh | sudo bash
```

### Manual Install

```bash
git clone https://github.com/XFAISAL/tabby-arabic-fix.git
cd tabby-arabic-fix
sudo bash fix-tabby-arabic.sh
```

Then **restart Tabby**.

---

## السكربت | The Script

```bash
sudo bash fix-tabby-arabic.sh
```

**What it does:**
1. Creates a backup of the original file
2. Patches `tabby-terminal/dist/index.js` to skip WebGL and Canvas renderers
3. xterm.js falls back to DOM renderer → browser handles Arabic text shaping

**To verify it's working:**
```bash
ELECTRON_ENABLE_LOGGING=1 /opt/Tabby/tabby --no-sandbox 2>&1 | grep arabic
# Should output: [tabby-arabic] Using DOM renderer for Arabic text support
```

---

## الاستعادة | Restore Original

```bash
sudo bash fix-tabby-arabic.sh --restore
```

Or manually:
```bash
sudo cp /opt/Tabby/resources/builtin-plugins/tabby-terminal/dist/index.js.backup \
        /opt/Tabby/resources/builtin-plugins/tabby-terminal/dist/index.js
```

---

## ملاحظات | Notes

### Trade-offs
| | DOM Renderer | WebGL/Canvas |
|---|---|---|
| Arabic text | ✅ Connected & correct | ❌ Broken |
| Performance (normal use) | ✅ Good | ✅ Excellent |
| Performance (heavy output) | ⚠️ Slower with large output | ✅ Fast |
| GPU usage | ✅ Lower | ⚠️ Higher |

For everyday terminal usage (commands, SSH, editing), you won't notice any difference. The slowdown only appears with massive text output (e.g., `cat` on a huge file).

### After Tabby Updates
Re-run the script after each Tabby update:
```bash
sudo bash fix-tabby-arabic.sh
```

### Tested On
- Tabby v1.0.230
- Ubuntu 24.04
- xterm.js (bundled with Tabby)

---

## كيف يشتغل | How It Works

```
xterm.js Terminal Rendering Pipeline:

┌─────────────┐     ┌──────────────┐     ┌─────────────────┐
│  Text Data  │ ──→ │   Renderer   │ ──→ │     Display     │
│  "مرحبا"    │     │              │     │                 │
└─────────────┘     │ WebGL ❌      │     │  م ر ح ب ا  ❌  │
                    │ Canvas ❌     │     │                 │
                    │ DOM ✅        │     │  مرحبا  ✅      │
                    └──────────────┘     └─────────────────┘

DOM renderer → Browser text shaping → Arabic letters connect properly
```

---

## المساهمة | Contributing

Pull requests welcome! Ideas for improvement:

- [ ] Auto-detect Tabby installation path
- [ ] Support macOS and Windows paths
- [ ] Create a proper Tabby plugin when plugin API supports it
- [ ] Upstream the fix to xterm.js

---

## شكر | Credits

- Inspired by the discussion in [xterm.js#701](https://github.com/xtermjs/xterm.js/issues/701)
- VS Code's `gpuAcceleration: off` discovery from the community
- Built with frustration and determination 🇸🇦

## الرخصة | License

MIT
