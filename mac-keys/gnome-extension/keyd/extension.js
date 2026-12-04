import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import GLib from 'gi://GLib';
import Gio from 'gi://Gio';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';

function getPipePath() {
    let runtimeDir = GLib.getenv('XDG_RUNTIME_DIR');
    if (!runtimeDir) {
        runtimeDir = `/run/user/${new TextDecoder().decode(
            GLib.spawn_command_line_sync('id -u')[1]
        ).trim()}`;
    }
    return `${runtimeDir}/keyd.fifo`;
}

function ensurePipe(path) {
    const file = Gio.File.new_for_path(path);
    if (!file.query_exists(null)) {
        GLib.spawn_command_line_sync(`mkfifo "${path}"`);
    }
    return file;
}

export default class KeydExtension extends Extension {
    enable() {
        this._pipe = null;
        this._file = null;

        if (!GLib.find_program_in_path('keyd-application-mapper')) {
            return;
        }

        const path = getPipePath();
        this._file = ensurePipe(path);
        this._openPipe();

        global.display.connectObject(
            'notify::focus-window',
            () => this._sendActiveWindow(),
            this
        );

        Main.layoutManager.connectObject(
            'system-modal-opened',
            () => this._send(`system-modal\t${global.stage.get_title() ?? ''}\n`),
            this
        );

        GLib.spawn_command_line_async('keyd-application-mapper -d');
    }

    disable() {
        global.display.disconnectObject(this);
        Main.layoutManager.disconnectObject(this);

        if (this._pipe) {
            try {
                this._pipe.close(null);
            } catch {
                // ignore close errors during disable
            }
            this._pipe = null;
        }
        this._file = null;

        if (GLib.find_program_in_path('pkill')) {
            try {
                GLib.spawn_command_line_async('pkill -f keyd-application-mapper');
            } catch {
                // ignore if not running
            }
        }
    }

    _openPipe() {
        if (!this._file)
            return;
        this._file.append_to_async(0, 0, null, (file, res) => {
            try {
                this._pipe = file.append_to_finish(res);
                this._sendActiveWindow();
            } catch {
                this._pipe = null;
            }
        });
    }

    _sendActiveWindow() {
        const win = global.display.focus_window;
        const cls = win ? (win.get_wm_class() ?? 'root') : 'root';
        const title = win ? (win.get_title() ?? '') : '';
        this._send(`${cls}\t${title}\n`);
    }

    _send(msg) {
        if (!this._pipe) {
            this._openPipe();
            return;
        }

        try {
            this._pipe.write(msg, null);
        } catch {
            this._pipe = null;
            this._openPipe();
        }
    }
}
