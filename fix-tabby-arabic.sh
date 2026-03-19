#!/bin/bash
# ============================================
# Tabby Arabic Fix
# Enables DOM renderer for Arabic text support
# ============================================

set -e

# Detect Tabby installation
if [ -f "/opt/Tabby/resources/builtin-plugins/tabby-terminal/dist/index.js" ]; then
    FILE="/opt/Tabby/resources/builtin-plugins/tabby-terminal/dist/index.js"
elif [ -f "/usr/lib/tabby/resources/builtin-plugins/tabby-terminal/dist/index.js" ]; then
    FILE="/usr/lib/tabby/resources/builtin-plugins/tabby-terminal/dist/index.js"
else
    echo "ERROR: Could not find Tabby installation"
    echo "Please provide the path manually:"
    echo "  sudo bash fix-tabby-arabic.sh /path/to/tabby-terminal/dist/index.js"
    exit 1
fi

[ -n "$1" ] && [ "$1" != "--restore" ] && FILE="$1"
BACKUP="$FILE.backup"

# Restore mode
if [ "$1" = "--restore" ]; then
    if [ -f "$BACKUP" ]; then
        cp "$BACKUP" "$FILE"
        echo "✅ Original file restored. Restart Tabby."
    else
        echo "❌ No backup found at $BACKUP"
    fi
    exit 0
fi

# Check if already patched
if grep -q "ARABIC FIX" "$FILE" 2>/dev/null; then
    echo "✅ Already patched!"
    exit 0
fi

# Create backup
if [ ! -f "$BACKUP" ]; then
    cp "$FILE" "$BACKUP"
    echo "📦 Backup created: $BACKUP"
fi

# Apply patch
python3 -c "
import sys

with open('$FILE', 'r') as f:
    content = f.read()

old = '''            if (this.enableWebGL) {
                this.webGLAddon = new addon_webgl.WebglAddon();
                this.xterm.loadAddon(this.webGLAddon);
                this.platformService.displayMetricsChanged\$.pipe((0,external_rxjs_.takeUntil)(this.destroyed\$)).subscribe(() => {
                    var _a;
                    (_a = this.webGLAddon) === null || _a === void 0 ? void 0 : _a.clearTextureAtlas();
                });
            }
            else {
                this.canvasAddon = new addon_canvas.CanvasAddon();
                this.xterm.loadAddon(this.canvasAddon);
                this.platformService.displayMetricsChanged\$.pipe((0,external_rxjs_.takeUntil)(this.destroyed\$)).subscribe(() => {
                    var _a;
                    (_a = this.canvasAddon) === null || _a === void 0 ? void 0 : _a.clearTextureAtlas();
                });
            }'''

new = '''            // ARABIC FIX: Skip WebGL and Canvas renderers, use DOM renderer instead
            console.log('[tabby-arabic] Using DOM renderer for Arabic text support');
            if (false && this.enableWebGL) {
                this.webGLAddon = new addon_webgl.WebglAddon();
                this.xterm.loadAddon(this.webGLAddon);
                this.platformService.displayMetricsChanged\$.pipe((0,external_rxjs_.takeUntil)(this.destroyed\$)).subscribe(() => {
                    var _a;
                    (_a = this.webGLAddon) === null || _a === void 0 ? void 0 : _a.clearTextureAtlas();
                });
            }
            else if (false) {
                this.canvasAddon = new addon_canvas.CanvasAddon();
                this.xterm.loadAddon(this.canvasAddon);
                this.platformService.displayMetricsChanged\$.pipe((0,external_rxjs_.takeUntil)(this.destroyed\$)).subscribe(() => {
                    var _a;
                    (_a = this.canvasAddon) === null || _a === void 0 ? void 0 : _a.clearTextureAtlas();
                });
            }'''

if old in content:
    content = content.replace(old, new)
    with open('$FILE', 'w') as f:
        f.write(content)
    print('✅ Arabic fix applied successfully!')
    print('🔄 Restart Tabby to apply changes.')
else:
    print('❌ Could not find target code. Tabby version may have changed.')
    sys.exit(1)
"
