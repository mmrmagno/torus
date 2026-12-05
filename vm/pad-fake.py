import fcntl
import os
import struct
import sys
import time

UI_SET_EVBIT, UI_SET_KEYBIT, UI_SET_ABSBIT = 0x40045564, 0x40045565, 0x40045567
UI_DEV_SETUP, UI_ABS_SETUP, UI_DEV_CREATE, UI_DEV_DESTROY = 0x405C5503, 0x401C5504, 0x5501, 0x5502
KEYS = {"ps": 0x13C, "a": 0x130, "b": 0x131}
HAT = {"up": (0x11, -1), "down": (0x11, 1), "left": (0x10, -1), "right": (0x10, 1)}

fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
for ev in (1, 3):
    fcntl.ioctl(fd, UI_SET_EVBIT, ev)
for k in KEYS.values():
    fcntl.ioctl(fd, UI_SET_KEYBIT, k)
for code, lo, hi in ((0, 0, 255), (1, 0, 255), (0x10, -1, 1), (0x11, -1, 1)):
    fcntl.ioctl(fd, UI_SET_ABSBIT, code)
    fcntl.ioctl(fd, UI_ABS_SETUP, struct.pack("HHiiiiii", code, 0, 128 if hi == 255 else 0, lo, hi, 0, 0, 0))
fcntl.ioctl(fd, UI_DEV_SETUP, struct.pack("HHHH80sI", 0x06, 0x054C, 0x0CE6, 1, b"Parity Pad", 0))
fcntl.ioctl(fd, UI_DEV_CREATE)
print("ready", flush=True)


def send(t, c, v):
    os.write(fd, struct.pack("llHHi", 0, 0, t, c, v) + struct.pack("llHHi", 0, 0, 0, 0, 0))


for line in sys.stdin:
    w = line.split()
    if not w:
        continue
    if w[0] == "sleep":
        time.sleep(float(w[1]))
    elif w[0] in KEYS:
        send(1, KEYS[w[0]], 1)
        time.sleep(0.03)
        send(1, KEYS[w[0]], 0)
    elif w[0] in HAT:
        code, v = HAT[w[0]]
        send(3, code, v)
        time.sleep(0.03)
        send(3, code, 0)
    time.sleep(0.15)
time.sleep(0.3)
fcntl.ioctl(fd, UI_DEV_DESTROY)
