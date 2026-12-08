#!/usr/bin/env python3
import sys, time, subprocess, threading
import dbus
import dbus.service
from gi.repository import GLib

mac = sys.argv[1].upper()
if len(mac) != 17:
    sys.exit(1)

dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
bus = dbus.SystemBus()

class Agent(dbus.service.Object):
    @dbus.service.method("org.bluez.Agent1", in_signature="", out_signature="")
    def Release(self):
        pass
    @dbus.service.method("org.bluez.Agent1", in_signature="os", out_signature="")
    def AuthorizeService(self, device, uuid):
        return
    @dbus.service.method("org.bluez.Agent1", in_signature="o", out_signature="s")
    def RequestPinCode(self, device):
        return "0000"
    @dbus.service.method("org.bluez.Agent1", in_signature="o", out_signature="u")
    def RequestPasskey(self, device):
        return dbus.UInt32(0)
    @dbus.service.method("org.bluez.Agent1", in_signature="ouq", out_signature="")
    def DisplayPasskey(self, device, passkey, entered):
        pass
    @dbus.service.method("org.bluez.Agent1", in_signature="os", out_signature="")
    def DisplayPinCode(self, device, pincode):
        pass
    @dbus.service.method("org.bluez.Agent1", in_signature="ou", out_signature="")
    def RequestConfirmation(self, device, passkey):
        return
    @dbus.service.method("org.bluez.Agent1", in_signature="o", out_signature="")
    def RequestAuthorization(self, device):
        return
    @dbus.service.method("org.bluez.Agent1", in_signature="", out_signature="")
    def Cancel(self):
        pass

Agent(bus, "/strawhat/agent")
am = dbus.Interface(bus.get_object("org.bluez", "/org/bluez"), "org.bluez.AgentManager1")
try:
    am.RegisterAgent("/strawhat/agent", "NoInputNoOutput")
except dbus.exceptions.DBusException:
    pass
am.RequestDefaultAgent("/strawhat/agent")

mgr = dbus.Interface(bus.get_object("org.bluez", "/"), "org.freedesktop.DBus.ObjectManager")
path = None
for obj, ifs in mgr.GetManagedObjects().items():
    dev = ifs.get("org.bluez.Device1")
    if dev and str(dev.get("Address", "")).upper() == mac:
        path = obj
        break
if not path:
    print("CONNECT_FAIL device not in range")
    sys.exit(0)

obj = bus.get_object("org.bluez", path)
props = dbus.Interface(obj, "org.freedesktop.DBus.Properties")
dev = dbus.Interface(obj, "org.bluez.Device1")
loop = GLib.MainLoop()

def work():
    try:
        props.Set("org.bluez.Device1", "Trusted", dbus.Boolean(True))
        if not bool(props.Get("org.bluez.Device1", "Paired")):
            dev.Pair(timeout=40)
        dev.Connect(timeout=40)
        print("CONNECT_OK", flush=True)
    except Exception as exc:
        print("CONNECT_FAIL", exc, flush=True)
    time.sleep(2)
    card = "bluez_card." + mac.replace(":", "_")
    subprocess.run(["pactl", "set-card-profile", card, "a2dp-sink"], check=False)
    try:
        bat = int(props.Get("org.bluez.Battery1", "Percentage"))
        print(f"Battery Percentage: 0x{bat:02x} ({bat})", flush=True)
    except Exception:
        pass
    subprocess.run(["bluetoothctl", "info", mac])
    loop.quit()

threading.Thread(target=work, daemon=True).start()
loop.run()
