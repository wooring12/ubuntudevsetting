#!/usr/bin/env python3
"""Ubuntu GNOME Top Bar (AppIndicator / StatusNotifierItem) Live Monitors:
1. RunCat: Animated running cat (speed proportional to CPU usage) + live CPU% label
2. Docker: Whale icon + live running container count (`N up`) + compact menu + fixed-height scrollable GTK3 window
"""
import http.client
import json
import os
import shutil
import socket
import subprocess

import gi
gi.require_version("Gio", "2.0")
gi.require_version("GLib", "2.0")
gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
from gi.repository import Gdk, Gio, GLib, Gtk

BASE_DIR = os.path.expanduser("~/.local/share/topbar-monitors")
ICON_DIR = os.path.join(BASE_DIR, "icons")
INLINE_CONTAINER_LIMIT = 6

SNI_XML = """
<node>
  <interface name="org.kde.StatusNotifierItem">
    <property name="Category" type="s" access="read"/>
    <property name="Id" type="s" access="read"/>
    <property name="Title" type="s" access="read"/>
    <property name="Status" type="s" access="read"/>
    <property name="WindowId" type="i" access="read"/>
    <property name="IconThemePath" type="s" access="read"/>
    <property name="Menu" type="o" access="read"/>
    <property name="ItemIsMenu" type="b" access="read"/>
    <property name="IconName" type="s" access="read"/>
    <property name="OverlayIconName" type="s" access="read"/>
    <property name="AttentionIconName" type="s" access="read"/>
    <property name="XAyatanaLabel" type="s" access="read"/>
    <property name="XAyatanaLabelGuide" type="s" access="read"/>
    <property name="XAyatanaOrderingIndex" type="u" access="read"/>
    <method name="SecondaryActivate">
      <arg name="x" type="i" direction="in"/>
      <arg name="y" type="i" direction="in"/>
    </method>
    <method name="XAyatanaSecondaryActivate">
      <arg name="timestamp" type="u" direction="in"/>
    </method>
    <method name="ContextMenu">
      <arg name="x" type="i" direction="in"/>
      <arg name="y" type="i" direction="in"/>
    </method>
    <method name="Scroll">
      <arg name="delta" type="i" direction="in"/>
      <arg name="orientation" type="s" direction="in"/>
    </method>
    <signal name="NewTitle"/>
    <signal name="NewIcon"/>
    <signal name="NewStatus">
      <arg name="status" type="s"/>
    </signal>
    <signal name="XAyatanaNewLabel">
      <arg name="label" type="s"/>
      <arg name="guide" type="s"/>
    </signal>
  </interface>
</node>
"""

DBUSMENU_XML = """
<node>
  <interface name="com.canonical.dbusmenu">
    <property name="Version" type="u" access="read"/>
    <property name="TextDirection" type="s" access="read"/>
    <property name="Status" type="s" access="read"/>
    <property name="IconThemePath" type="as" access="read"/>
    <method name="GetLayout">
      <arg type="i" name="parentId" direction="in"/>
      <arg type="i" name="recursionDepth" direction="in"/>
      <arg type="as" name="propertyNames" direction="in"/>
      <arg type="u" name="revision" direction="out"/>
      <arg type="(ia{sv}av)" name="layout" direction="out"/>
    </method>
    <method name="GetGroupProperties">
      <arg type="ai" name="ids" direction="in"/>
      <arg type="as" name="propertyNames" direction="in"/>
      <arg type="a(ia{sv})" name="properties" direction="out"/>
    </method>
    <method name="GetProperty">
      <arg type="i" name="id" direction="in"/>
      <arg type="s" name="name" direction="in"/>
      <arg type="v" name="value" direction="out"/>
    </method>
    <method name="Event">
      <arg type="i" name="id" direction="in"/>
      <arg type="s" name="eventId" direction="in"/>
      <arg type="v" name="data" direction="in"/>
      <arg type="u" name="timestamp" direction="in"/>
    </method>
    <method name="EventGroup">
      <arg type="a(isvu)" name="events" direction="in"/>
      <arg type="ai" name="idErrors" direction="out"/>
    </method>
    <method name="AboutToShow">
      <arg type="i" name="id" direction="in"/>
      <arg type="b" name="needUpdate" direction="out"/>
    </method>
    <method name="AboutToShowGroup">
      <arg type="ai" name="ids" direction="in"/>
      <arg type="ai" name="updatesNeeded" direction="out"/>
      <arg type="ai" name="idErrors" direction="out"/>
    </method>
    <signal name="ItemsPropertiesUpdated">
      <arg type="a(ia{sv})" name="updatedProps"/>
      <arg type="a(ias)" name="removedProps"/>
    </signal>
    <signal name="LayoutUpdated">
      <arg type="u" name="revision"/>
      <arg type="i" name="parent"/>
    </signal>
  </interface>
</node>
"""

POPUP_CSS = b"""
window.docker-popup {
  background-color: #1e1e2e;
  color: #cdd6f4;
  border-radius: 12px;
  border: 1px solid #45475a;
}
.docker-header {
  padding: 10px 12px 6px 12px;
  border-bottom: 1px solid #313244;
}
.docker-title {
  font-weight: 700;
  font-size: 13px;
  color: #cdd6f4;
}
.docker-sub {
  font-size: 11px;
  color: #a6adc8;
}
entry.docker-search {
  background-color: #313244;
  color: #cdd6f4;
  border: 1px solid #45475a;
  border-radius: 8px;
  padding: 4px 8px;
  margin: 6px 12px;
  font-size: 12px;
}
.docker-row {
  background-color: #252538;
  border-radius: 8px;
  padding: 7px 10px;
  margin: 3px 8px;
  border: 1px solid #313244;
}
.docker-cname {
  font-weight: 600;
  font-size: 12px;
  color: #cdd6f4;
}
.docker-cstatus {
  font-size: 11px;
  color: #9399b2;
}
.dot-up {
  color: #a6e3a1;
  font-weight: 700;
}
.dot-warn {
  color: #f9e2af;
  font-weight: 700;
}
.dot-down {
  color: #6c7086;
  font-weight: 700;
}
button.act-btn {
  background-image: none;
  background-color: #313244;
  color: #cdd6f4;
  border: 1px solid #45475a;
  border-radius: 6px;
  padding: 2px 7px;
  font-size: 11px;
  min-height: 22px;
}
button.act-btn:hover {
  background-color: #45475a;
}
button.act-danger:hover {
  background-color: #f38ba8;
  color: #11111b;
}
"""


def ensure_icons_and_css():
    os.makedirs(ICON_DIR, exist_ok=True)
    runcat_ext = os.path.expanduser(
        "~/.local/share/gnome-shell/extensions/runcat@kolesnikov.se/resources/icons/runcat"
    )
    idle_src = os.path.join(runcat_ext, "idle", "sprite-0-symbolic.svg")
    if os.path.exists(idle_src):
        shutil.copy2(idle_src, os.path.join(ICON_DIR, "runcat-idle-symbolic.svg"))
    for i in range(5):
        act_src = os.path.join(runcat_ext, "active", f"sprite-{i}-symbolic.svg")
        if os.path.exists(act_src):
            shutil.copy2(act_src, os.path.join(ICON_DIR, f"runcat-{i}-symbolic.svg"))

    docker_ext_icon = os.path.expanduser(
        "~/.local/share/gnome-shell/extensions/docker@stickman_0x00.com/resources/docker_white.png"
    )
    if os.path.exists(docker_ext_icon):
        shutil.copy2(docker_ext_icon, os.path.join(ICON_DIR, "docker-topbar.png"))

    screen = Gdk.Screen.get_default()
    if screen is not None:
        provider = Gtk.CssProvider()
        provider.load_from_data(POPUP_CSS)
        Gtk.StyleContext.add_provider_for_screen(
            screen, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )


class UnixHTTPConnection(http.client.HTTPConnection):
    def __init__(self, sock_path, timeout=1.5):
        super().__init__("localhost", timeout=timeout)
        self.sock_path = sock_path

    def connect(self):
        self.sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.sock.settimeout(self.timeout)
        self.sock.connect(self.sock_path)


def query_docker_containers():
    sock_path = "/var/run/docker.sock"
    if not os.path.exists(sock_path):
        return None
    try:
        conn = UnixHTTPConnection(sock_path, timeout=1.5)
        conn.request("GET", "/containers/json?all=1")
        resp = conn.getresponse()
        if resp.status != 200:
            conn.close()
            return None
        data = json.loads(resp.read().decode("utf-8"))
        conn.close()
        return data
    except Exception:
        return None


class TopBarIndicator:
    sni_info = Gio.DBusNodeInfo.new_for_xml(SNI_XML).interfaces[0]
    menu_info = Gio.DBusNodeInfo.new_for_xml(DBUSMENU_XML).interfaces[0]

    def __init__(self, bus_name, item_id, title, icon_name, label, ordering_index=0):
        self.bus_name = bus_name
        self.item_id = item_id
        self.title = title
        self.icon_name = icon_name
        self.label = label
        self.label_guide = "100%"
        self.ordering_index = ordering_index
        self.revision = 1
        self.nodes = {}
        self.callbacks = {}
        self.on_secondary_activate = None

        addr = Gio.dbus_address_get_for_bus_sync(Gio.BusType.SESSION, None)
        self.conn = Gio.DBusConnection.new_for_address_sync(
            addr,
            Gio.DBusConnectionFlags.AUTHENTICATION_CLIENT
            | Gio.DBusConnectionFlags.MESSAGE_BUS_CONNECTION,
            None,
            None,
        )
        self.conn.register_object(
            "/StatusNotifierItem",
            self.sni_info,
            self._on_sni_call,
            self._on_sni_get_prop,
            None,
        )
        self.conn.register_object(
            "/MenuBar",
            self.menu_info,
            self._on_menu_call,
            self._on_menu_get_prop,
            None,
        )
        Gio.bus_own_name_on_connection(
            self.conn,
            self.bus_name,
            Gio.BusNameOwnerFlags.NONE,
            self._on_name_acquired,
            None,
        )
        self.conn.signal_subscribe(
            "org.freedesktop.DBus",
            "org.freedesktop.DBus",
            "NameOwnerChanged",
            "/org/freedesktop/DBus",
            "org.kde.StatusNotifierWatcher",
            Gio.DBusSignalFlags.NONE,
            self._on_watcher_changed,
        )

    def _register_with_watcher(self):
        try:
            self.conn.call_sync(
                "org.kde.StatusNotifierWatcher",
                "/StatusNotifierWatcher",
                "org.kde.StatusNotifierWatcher",
                "RegisterStatusNotifierItem",
                GLib.Variant("(s)", (self.bus_name,)),
                None,
                Gio.DBusCallFlags.NONE,
                2000,
                None,
            )
        except Exception:
            pass

    def _on_name_acquired(self, conn, name):
        self._register_with_watcher()

    def _on_watcher_changed(self, conn, sender, path, iface, sig, params):
        _, _, new_owner = params.unpack()
        if new_owner:
            self._register_with_watcher()

    def set_icon_and_label(self, icon_name=None, label=None):
        changed = {}
        if icon_name is not None and icon_name != self.icon_name:
            self.icon_name = icon_name
            changed["IconName"] = GLib.Variant("s", self.icon_name)
        if label is not None and label != self.label:
            self.label = label
            changed["XAyatanaLabel"] = GLib.Variant("s", self.label)
        if not changed:
            return
        self.conn.emit_signal(
            None,
            "/StatusNotifierItem",
            "org.freedesktop.DBus.Properties",
            "PropertiesChanged",
            GLib.Variant("(sa{sv}as)", ("org.kde.StatusNotifierItem", changed, [])),
        )
        if "IconName" in changed:
            self.conn.emit_signal(
                None, "/StatusNotifierItem", "org.kde.StatusNotifierItem", "NewIcon", None
            )
        if "XAyatanaLabel" in changed:
            self.conn.emit_signal(
                None,
                "/StatusNotifierItem",
                "org.kde.StatusNotifierItem",
                "XAyatanaNewLabel",
                GLib.Variant("(ss)", (self.label, self.label_guide)),
            )

    def set_menu(self, root_children):
        self.nodes = {}
        self.callbacks = {}
        next_id = [1]

        def build(item):
            nid = next_id[0]
            next_id[0] += 1
            if item.get("sep"):
                props = {"type": GLib.Variant("s", "separator"), "visible": GLib.Variant("b", True)}
                self.nodes[nid] = (props, [])
                return nid
            props = {
                "label": GLib.Variant("s", item.get("label", "")),
                "enabled": GLib.Variant("b", item.get("enabled", True)),
                "visible": GLib.Variant("b", True),
            }
            kids = item.get("children") or []
            child_ids = []
            if kids:
                props["children-display"] = GLib.Variant("s", "submenu")
                for k in kids:
                    child_ids.append(build(k))
            if item.get("cb"):
                self.callbacks[nid] = item["cb"]
            self.nodes[nid] = (props, child_ids)
            return nid

        top_ids = [build(it) for it in root_children]
        self.nodes[0] = ({"children-display": GLib.Variant("s", "submenu")}, top_ids)
        self.revision += 1
        self.conn.emit_signal(
            None,
            "/MenuBar",
            "com.canonical.dbusmenu",
            "LayoutUpdated",
            GLib.Variant("(ui)", (self.revision, 0)),
        )

    def _serialize_node(self, nid, depth):
        props, child_ids = self.nodes.get(nid, ({}, []))
        children_variants = []
        if depth != 0:
            next_depth = -1 if depth < 0 else depth - 1
            for cid in child_ids:
                children_variants.append(GLib.Variant("(ia{sv}av)", self._serialize_node(cid, next_depth)))
        return (nid, props, children_variants)

    def _on_sni_get_prop(self, conn, sender, path, iface, prop):
        mapping = {
            "Category": GLib.Variant("s", "SystemServices"),
            "Id": GLib.Variant("s", self.item_id),
            "Title": GLib.Variant("s", self.title),
            "Status": GLib.Variant("s", "Active"),
            "WindowId": GLib.Variant("i", 0),
            "IconThemePath": GLib.Variant("s", ICON_DIR),
            "Menu": GLib.Variant("o", "/MenuBar"),
            "ItemIsMenu": GLib.Variant("b", True),
            "IconName": GLib.Variant("s", self.icon_name),
            "OverlayIconName": GLib.Variant("s", ""),
            "AttentionIconName": GLib.Variant("s", ""),
            "XAyatanaLabel": GLib.Variant("s", self.label),
            "XAyatanaLabelGuide": GLib.Variant("s", self.label_guide),
            "XAyatanaOrderingIndex": GLib.Variant("u", self.ordering_index),
        }
        return mapping.get(prop)

    def _on_sni_call(self, conn, sender, path, iface, method, params, invocation):
        if method in ("SecondaryActivate", "XAyatanaSecondaryActivate") and self.on_secondary_activate:
            GLib.idle_add(self.on_secondary_activate)
            invocation.return_value(None)
            return
        if method == "Activate":
            invocation.return_dbus_error(
                "org.freedesktop.DBus.Error.UnknownMethod", "Menu-driven indicator"
            )
            return
        invocation.return_value(None)

    def _on_menu_get_prop(self, conn, sender, path, iface, prop):
        mapping = {
            "Version": GLib.Variant("u", 3),
            "TextDirection": GLib.Variant("s", "ltr"),
            "Status": GLib.Variant("s", "normal"),
            "IconThemePath": GLib.Variant("as", [ICON_DIR]),
        }
        return mapping.get(prop)

    def _on_menu_call(self, conn, sender, path, iface, method, params, invocation):
        if method == "GetLayout":
            parent_id, depth, _ = params.unpack()
            if parent_id not in self.nodes:
                parent_id = 0
            layout = self._serialize_node(parent_id, depth)
            invocation.return_value(GLib.Variant("(u(ia{sv}av))", (self.revision, layout)))
        elif method == "GetGroupProperties":
            ids, _ = params.unpack()
            res = [(i, self.nodes[i][0]) for i in ids if i in self.nodes]
            invocation.return_value(GLib.Variant("(a(ia{sv}))", (res,)))
        elif method == "GetProperty":
            nid, prop = params.unpack()
            val = self.nodes.get(nid, ({}, []))[0].get(prop, GLib.Variant("s", ""))
            invocation.return_value(GLib.Variant("(v)", (val,)))
        elif method == "Event":
            nid, event_id, _, _ = params.unpack()
            if event_id == "clicked" and nid in self.callbacks:
                GLib.idle_add(self.callbacks[nid])
            invocation.return_value(None)
        elif method == "EventGroup":
            events = params.unpack()[0]
            for nid, event_id, _, _ in events:
                if event_id == "clicked" and nid in self.callbacks:
                    GLib.idle_add(self.callbacks[nid])
            invocation.return_value(GLib.Variant("(ai)", ([],)))
        elif method == "AboutToShow":
            nid = params.unpack()[0]
            if hasattr(self, "on_about_to_show") and nid == 0:
                self.on_about_to_show()
            invocation.return_value(GLib.Variant("(b)", (False,)))
        elif method == "AboutToShowGroup":
            invocation.return_value(GLib.Variant("(aiai)", ([], [])))
        else:
            invocation.return_value(None)


class DockerScrollWindow:
    """고정 높이(최대 320px, 약 6~7개 표시) + 마우스 휠/스크롤바를 지원하는 컨테이너 제어 창"""

    def __init__(self, controller):
        self.ctrl = controller
        self.win = None
        self.list_box = None
        self.summary_label = None
        self.search_entry = None
        self.filter_text = ""

    def toggle(self):
        if self.win is not None and self.win.get_visible():
            self.win.hide()
            return False
        self.show()
        return False

    def show(self):
        if self.win is None:
            self._build_window()
        self.populate(query_docker_containers() or [])
        self.win.show_all()
        self.win.present()
        return False

    def _build_window(self):
        self.win = Gtk.Window(type=Gtk.WindowType.TOPLEVEL)
        self.win.set_title("Docker 컨테이너 모니터")
        self.win.set_default_size(460, 410)
        self.win.set_resizable(True)
        self.win.set_keep_above(True)
        self.win.set_type_hint(Gdk.WindowTypeHint.DIALOG)
        self.win.set_position(Gtk.WindowPosition.MOUSE)
        self.win.get_style_context().add_class("docker-popup")
        self.win.connect("delete-event", lambda w, _e: (w.hide(), True)[1])
        self.win.connect("key-press-event", self._on_key)

        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.win.add(root)

        hdr = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        hdr.get_style_context().add_class("docker-header")
        title_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        lbl_t = Gtk.Label(label="Docker 컨테이너 상태", xalign=0)
        lbl_t.get_style_context().add_class("docker-title")
        self.summary_label = Gtk.Label(label="", xalign=0)
        self.summary_label.get_style_context().add_class("docker-sub")
        title_box.pack_start(lbl_t, False, False, 0)
        title_box.pack_start(self.summary_label, False, False, 0)
        hdr.pack_start(title_box, True, True, 0)

        btn_ref = Gtk.Button(label="새로고침")
        btn_ref.get_style_context().add_class("act-btn")
        btn_ref.connect("clicked", lambda _b: self.populate(query_docker_containers() or []))
        btn_close = Gtk.Button(label="닫기")
        btn_close.get_style_context().add_class("act-btn")
        btn_close.connect("clicked", lambda _b: self.win.hide())
        hdr.pack_end(btn_close, False, False, 0)
        hdr.pack_end(btn_ref, False, False, 0)
        root.pack_start(hdr, False, False, 0)

        self.search_entry = Gtk.SearchEntry()
        self.search_entry.set_placeholder_text("컨테이너 이름 필터")
        self.search_entry.get_style_context().add_class("docker-search")
        self.search_entry.connect("search-changed", self._on_search)
        root.pack_start(self.search_entry, False, False, 0)

        scroller = Gtk.ScrolledWindow()
        scroller.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        scroller.set_min_content_height(280)
        scroller.set_max_content_height(320)
        scroller.set_propagate_natural_height(True)

        self.list_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        scroller.add(self.list_box)
        root.pack_start(scroller, True, True, 4)

    def _on_key(self, win, event):
        if event.keyval == Gdk.KEY_Escape:
            win.hide()
            return True
        return False

    def _on_search(self, entry):
        self.filter_text = entry.get_text().strip().lower()
        self.populate(query_docker_containers() or [])

    def populate(self, containers):
        if self.list_box is None:
            return
        for child in self.list_box.get_children():
            self.list_box.remove(child)

        running_cnt = sum(1 for c in containers if c.get("State") == "running")
        self.summary_label.set_text(f"실행 중 {running_cnt}개 / 전체 {len(containers)}개 (마우스 휠 스크롤)")

        ordered = sorted(
            containers,
            key=lambda c: (0 if c.get("State") == "running" else 1, (c.get("Names") or [""])[0]),
        )
        for c in ordered:
            cname = ((c.get("Names") or [c.get("Id", "")[:12]])[0]).lstrip("/")
            if self.filter_text and self.filter_text not in cname.lower():
                continue
            is_up = c.get("State") == "running"
            status = c.get("Status", "")

            row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
            row.get_style_context().add_class("docker-row")

            dot = Gtk.Label(label="●" if is_up else "○")
            if not is_up:
                dot.get_style_context().add_class("dot-down")
            elif "unhealthy" in status:
                dot.get_style_context().add_class("dot-warn")
            else:
                dot.get_style_context().add_class("dot-up")
            row.pack_start(dot, False, False, 0)

            info = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=1)
            lbl_name = Gtk.Label(label=cname, xalign=0)
            lbl_name.set_ellipsize(3)  # PANGO_ELLIPSIZE_END
            lbl_name.get_style_context().add_class("docker-cname")
            lbl_st = Gtk.Label(label=status, xalign=0)
            lbl_st.set_ellipsize(3)
            lbl_st.get_style_context().add_class("docker-cstatus")
            info.pack_start(lbl_name, False, False, 0)
            info.pack_start(lbl_st, False, False, 0)
            row.pack_start(info, True, True, 0)

            btn_logs = Gtk.Button(label="로그")
            btn_logs.get_style_context().add_class("act-btn")
            btn_logs.connect(
                "clicked",
                lambda _b, n=cname: self.ctrl.open_term(f"docker logs -f --tail 200 '{n}'; exec zsh")(),
            )
            row.pack_end(btn_logs, False, False, 0)

            if is_up:
                btn_stop = Gtk.Button(label="중지")
                btn_stop.get_style_context().add_class("act-btn")
                btn_stop.get_style_context().add_class("act-danger")
                btn_stop.connect("clicked", lambda _b, n=cname: self._act(["stop", n]))
                row.pack_end(btn_stop, False, False, 0)

                btn_rst = Gtk.Button(label="재시작")
                btn_rst.get_style_context().add_class("act-btn")
                btn_rst.connect("clicked", lambda _b, n=cname: self._act(["restart", n]))
                row.pack_end(btn_rst, False, False, 0)

                btn_sh = Gtk.Button(label="셸")
                btn_sh.get_style_context().add_class("act-btn")
                btn_sh.connect(
                    "clicked",
                    lambda _b, n=cname: self.ctrl.open_term(
                        f"docker exec -it '{n}' /bin/sh -c 'command -v bash >/dev/null && exec bash || exec sh'; exec zsh"
                    )(),
                )
                row.pack_end(btn_sh, False, False, 0)
            else:
                btn_start = Gtk.Button(label="시작")
                btn_start.get_style_context().add_class("act-btn")
                btn_start.connect("clicked", lambda _b, n=cname: self._act(["start", n]))
                row.pack_end(btn_start, False, False, 0)

            self.list_box.pack_start(row, False, False, 0)

        self.list_box.show_all()

    def _act(self, args):
        self.ctrl.run_docker_bg(args)()
        GLib.timeout_add(1300, lambda: (self.populate(query_docker_containers() or []), False)[1])


class RunCatController:
    def __init__(self):
        self.show_pct = True
        self.cpu_pct = 0.0
        self.mem_str = ""
        self.load_str = ""
        self.frame = 0
        self.prev_total = 0
        self.prev_idle = 0
        self._sample_cpu_mem()

        self.ind = TopBarIndicator(
            "org.ayatana.NotificationItem.runcat_monitor",
            "runcat-topbar",
            "RunCat CPU Monitor",
            "runcat-0-symbolic",
            f"{self.cpu_pct:.0f}%",
            ordering_index=10,
        )
        self.ind.label_guide = "100%"
        self._rebuild_menu()
        GLib.timeout_add(1500, self._on_sample_tick)
        self._schedule_next_frame()

    def _sample_cpu_mem(self):
        try:
            with open("/proc/stat", "r", encoding="utf-8") as f:
                parts = [int(x) for x in f.readline().split()[1:]]
            idle = parts[3] + (parts[4] if len(parts) > 4 else 0)
            total = sum(parts)
            dt = total - self.prev_total
            di = idle - self.prev_idle
            if self.prev_total > 0 and dt > 0:
                self.cpu_pct = max(0.0, min(100.0, (1.0 - di / dt) * 100.0))
            self.prev_total, self.prev_idle = total, idle
        except Exception:
            pass
        try:
            mem = {}
            with open("/proc/meminfo", "r", encoding="utf-8") as f:
                for line in f:
                    k, v = line.split(":", 1)
                    if k in ("MemTotal", "MemAvailable"):
                        mem[k] = int(v.strip().split()[0])
            t = mem.get("MemTotal", 1)
            u = t - mem.get("MemAvailable", 0)
            self.mem_str = f"{u / 1048576:.1f} / {t / 1048576:.1f} GiB ({int(u * 100 / t)}%)"
            with open("/proc/loadavg", "r", encoding="utf-8") as f:
                la = f.read().split()
                self.load_str = f"{la[0]} · {la[1]} · {la[2]}"
        except Exception:
            pass

    def _toggle_pct(self):
        self.show_pct = not self.show_pct
        self.ind.set_icon_and_label(label=f"{self.cpu_pct:.0f}%" if self.show_pct else "")
        self._rebuild_menu()
        return False

    def _open_sysmon(self):
        for cmd in (["gnome-system-monitor"], ["ptyxis", "--", "zsh", "-c", "top"]):
            if shutil.which(cmd[0]):
                subprocess.Popen(cmd, start_new_session=True)
                break
        return False

    def _rebuild_menu(self):
        self.ind.set_menu(
            [
                {"label": f"CPU 사용률: {self.cpu_pct:.1f}%  (Load {self.load_str})", "enabled": False},
                {"label": f"메모리 사용: {self.mem_str}", "enabled": False},
                {"sep": True},
                {
                    "label": "퍼센트 숫자 숨기기" if self.show_pct else "퍼센트 숫자 표시",
                    "cb": self._toggle_pct,
                },
                {"label": "시스템 모니터 열기", "cb": self._open_sysmon},
            ]
        )

    def _on_sample_tick(self):
        self._sample_cpu_mem()
        lbl = f"{self.cpu_pct:.0f}%" if self.show_pct else ""
        self.ind.set_icon_and_label(label=lbl)
        self._rebuild_menu()
        return True

    def _schedule_next_frame(self):
        if self.cpu_pct < 4.0:
            self.ind.set_icon_and_label(icon_name="runcat-idle-symbolic")
            delay = 600
        else:
            self.frame = (self.frame + 1) % 5
            self.ind.set_icon_and_label(icon_name=f"runcat-{self.frame}-symbolic")
            delay = max(65, int(360 - self.cpu_pct * 2.95))
        GLib.timeout_add(delay, self._on_frame_tick)

    def _on_frame_tick(self):
        self._schedule_next_frame()
        return False


class DockerController:
    def __init__(self):
        self.last_signature = None
        self.popup = DockerScrollWindow(self)
        self.ind = TopBarIndicator(
            "org.ayatana.NotificationItem.docker_monitor",
            "docker-topbar",
            "Docker Containers Monitor",
            "docker-topbar",
            "…",
            ordering_index=20,
        )
        self.ind.label_guide = "99 up"
        self.ind.on_secondary_activate = self.popup.toggle
        self.ind.on_about_to_show = lambda: self._refresh(force=True)
        self._refresh(force=True)
        GLib.timeout_add_seconds(5, self._on_tick)

    def run_docker_bg(self, args):
        def _run():
            subprocess.Popen(
                ["docker"] + args,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                start_new_session=True,
            )
            GLib.timeout_add(1200, lambda: (self._refresh(force=True), False)[1])
            return False
        return _run

    def open_term(self, shell_cmd):
        def _run():
            if shutil.which("ptyxis"):
                subprocess.Popen(["ptyxis", "--", "zsh", "-c", shell_cmd], start_new_session=True)
            return False
        return _run

    def _refresh(self, force=False):
        containers = query_docker_containers()
        if containers is None:
            self.ind.set_icon_and_label(label="off")
            if force or self.last_signature != "off":
                self.last_signature = "off"
                self.ind.set_menu([{"label": "Docker 데몬 오프라인", "enabled": False}])
            return

        running = sorted(
            [c for c in containers if c.get("State") == "running"],
            key=lambda x: (x.get("Names") or [""])[0],
        )
        stopped = sorted(
            [c for c in containers if c.get("State") != "running"],
            key=lambda x: (x.get("Names") or [""])[0],
        )
        self.ind.set_icon_and_label(label=f"{len(running)} up")

        sig = tuple(
            (c.get("Id", "")[:12], c.get("State", ""), c.get("Status", ""))
            for c in containers
        )
        if not force and sig == self.last_signature:
            return
        self.last_signature = sig

        def fmt_item(c, is_running):
            cname = ((c.get("Names") or [c.get("Id", "")[:12]])[0]).lstrip("/")
            status = c.get("Status", "")
            dot = "●" if is_up_flag(is_running) else "○"
            health = " [비정상]" if "unhealthy" in status else (" [정상]" if "healthy" in status else "")
            sub = [
                {"label": f"상태: {status}", "enabled": False},
                {"label": "로그 보기 (터미널)", "cb": self.open_term(f"docker logs -f --tail 200 '{cname}'; exec zsh")},
            ]
            if is_running:
                sub.extend(
                    [
                        {
                            "label": "컨테이너 셸 열기",
                            "cb": self.open_term(
                                f"docker exec -it '{cname}' /bin/sh -c 'command -v bash >/dev/null && exec bash || exec sh'; exec zsh"
                            ),
                        },
                        {"label": "재시작 (Restart)", "cb": self.run_docker_bg(["restart", cname])},
                        {"label": "중지 (Stop)", "cb": self.run_docker_bg(["stop", cname])},
                    ]
                )
            else:
                sub.append({"label": "시작 (Start)", "cb": self.run_docker_bg(["start", cname])})
            return {"label": f"{dot} {cname}{health}", "children": sub}

        def is_up_flag(v):
            return bool(v)

        # 상단바 기본 드롭다운은 최대 INLINE_CONTAINER_LIMIT(6개)까지만 짧게 표시하고,
        # 전체 목록은 고정 높이 스크롤 창으로 열도록 구성
        items = [
            {
                "label": f"전체 컨테이너 스크롤 창 열기 ({len(running)}/{len(containers)})",
                "cb": self.popup.show,
            },
            {"sep": True},
        ]

        for c in running[:INLINE_CONTAINER_LIMIT]:
            items.append(fmt_item(c, True))

        extra_cnt = len(running) - INLINE_CONTAINER_LIMIT
        if extra_cnt > 0:
            items.append(
                {
                    "label": f"외 {extra_cnt}개 더보기 (스크롤 창)…",
                    "cb": self.popup.show,
                }
            )

        if stopped:
            items.append(
                {
                    "label": f"중지된 컨테이너 {len(stopped)}개 보기 (스크롤 창)…",
                    "cb": self.popup.show,
                }
            )

        items.extend(
            [
                {"sep": True},
                {"label": "상태 새로고침", "cb": lambda: (self._refresh(force=True), False)[1]},
            ]
        )
        self.ind.set_menu(items)

    def _on_tick(self):
        self._refresh(force=False)
        return True


def main():
    Gtk.init([])
    ensure_icons_and_css()
    _runcat = RunCatController()
    _docker = DockerController()
    Gtk.main()


if __name__ == "__main__":
    main()
