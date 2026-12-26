#!/usr/bin/python
import ctypes
import ctypes.util
import os
import sys
import time

os.environ.setdefault("WEBKIT_DISABLE_COMPOSITING_MODE", "1")
os.environ.setdefault("WEBKIT_DISABLE_DMABUF_RENDERER", "1")
os.environ.setdefault("WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS", "1")
os.environ.setdefault("LIBGL_ALWAYS_SOFTWARE", "1")
os.environ.setdefault("GDK_BACKEND", "x11")
os.environ.setdefault("NO_AT_BRIDGE", "1")

URL = os.environ.get("PULSE_URL", "http://192.168.1.10:8130/").encode()
RELOAD_SECONDS = int(os.environ.get("PULSE_RELOAD", "900"))

def log(*a):
    print(time.strftime("%H:%M:%S"), *a, flush=True)

gtk = ctypes.CDLL("libgtk-3.so.0")
webkit = ctypes.CDLL("libwebkit2gtk-4.1.so.0")
gobj = ctypes.CDLL("libgobject-2.0.so.0")
glib = ctypes.CDLL("libglib-2.0.so.0")

c_void_p = ctypes.c_void_p
c_char_p = ctypes.c_char_p
c_int = ctypes.c_int
c_uint = ctypes.c_uint
c_bool = c_int

def bind(lib, name, restype, argtypes):
    fn = getattr(lib, name)
    fn.restype = restype
    fn.argtypes = argtypes
    return fn

gtk_init = bind(gtk, "gtk_init", None, [ctypes.POINTER(c_int), ctypes.POINTER(ctypes.POINTER(c_char_p))])
gtk_window_new = bind(gtk, "gtk_window_new", c_void_p, [c_int])
gtk_window_set_title = bind(gtk, "gtk_window_set_title", None, [c_void_p, c_char_p])
gtk_window_set_decorated = bind(gtk, "gtk_window_set_decorated", None, [c_void_p, c_bool])
gtk_window_set_default_size = bind(gtk, "gtk_window_set_default_size", None, [c_void_p, c_int, c_int])
gtk_window_fullscreen = bind(gtk, "gtk_window_fullscreen", None, [c_void_p])
gtk_container_add = bind(gtk, "gtk_container_add", None, [c_void_p, c_void_p])
gtk_widget_show_all = bind(gtk, "gtk_widget_show_all", None, [c_void_p])
gtk_main = bind(gtk, "gtk_main", None, [])
gtk_main_quit = bind(gtk, "gtk_main_quit", None, [])

webkit_web_view_new = bind(webkit, "webkit_web_view_new", c_void_p, [])
webkit_web_view_load_uri = bind(webkit, "webkit_web_view_load_uri", None, [c_void_p, c_char_p])
webkit_web_view_reload = bind(webkit, "webkit_web_view_reload", None, [c_void_p])

g_signal_connect_data = bind(gobj, "g_signal_connect_data", ctypes.c_ulong,
                             [c_void_p, c_char_p, c_void_p, c_void_p, c_void_p, c_int])
g_timeout_add_seconds = bind(glib, "g_timeout_add_seconds", c_uint,
                             [c_uint, c_void_p, c_void_p])

# Callback types
DESTROY_CB = ctypes.CFUNCTYPE(None, c_void_p, c_void_p)
LOAD_CHANGED_CB = ctypes.CFUNCTYPE(None, c_void_p, c_int, c_void_p)
LOAD_FAILED_CB = ctypes.CFUNCTYPE(c_bool, c_void_p, c_int, c_char_p, c_void_p, c_void_p)
TIMEOUT_CB = ctypes.CFUNCTYPE(c_bool, c_void_p)


def main():
    argc = c_int(1)
    argv_arr = (c_char_p * 2)(b"pulse-kiosk", None)
    argv = ctypes.cast(argv_arr, ctypes.POINTER(c_char_p))
    gtk_init(ctypes.byref(argc), ctypes.byref(argv))

    win = gtk_window_new(0)
    gtk_window_set_title(win, b"PULSE")
    gtk_window_set_decorated(win, 0)
    gtk_window_set_default_size(win, 1920, 1080)

    view = webkit_web_view_new()

    def on_destroy(_widget, _data):
        log("window destroyed")
        gtk_main_quit()

    def on_load_changed(_view, event, _data):
        pass

    def on_load_failed(_view, _event, uri, _error, _data):
        log("load failed", uri)
        def retry(_data):
            log("retry load")
            webkit_web_view_load_uri(view, URL)
            return False
        retry_cb = TIMEOUT_CB(retry)
        _keep.append(retry_cb)
        g_timeout_add_seconds(4, ctypes.cast(retry_cb, c_void_p), None)
        return True

    def on_reload(_data):
        log("periodic reload")
        webkit_web_view_reload(view)
        return True

    _keep = []
    destroy_cb = DESTROY_CB(on_destroy)
    lc_cb = LOAD_CHANGED_CB(on_load_changed)
    lf_cb = LOAD_FAILED_CB(on_load_failed)
    reload_cb = TIMEOUT_CB(on_reload)
    _keep.extend([destroy_cb, lc_cb, lf_cb, reload_cb])

    g_signal_connect_data(win, b"destroy", ctypes.cast(destroy_cb, c_void_p), None, None, 0)
    g_signal_connect_data(view, b"load-changed", ctypes.cast(lc_cb, c_void_p), None, None, 0)
    g_signal_connect_data(view, b"load-failed", ctypes.cast(lf_cb, c_void_p), None, None, 0)

    gtk_container_add(win, view)
    gtk_widget_show_all(win)
    gtk_window_fullscreen(win)
    log("loading", URL.decode())
    webkit_web_view_load_uri(view, URL)
    g_timeout_add_seconds(RELOAD_SECONDS, ctypes.cast(reload_cb, c_void_p), None)
    gtk_main()

if __name__ == "__main__":
    main()
