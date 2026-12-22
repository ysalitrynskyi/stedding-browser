# Guest helper: each connection on vsock port 4000 is passed to this guest's own sshd. The host
# reaches it through tart's Unix socket, so no network lies between them.
import ctypes, os, socket, struct, threading
libc = ctypes.CDLL(None, use_errno=True)
def check(r):
    if r < 0: raise OSError(ctypes.get_errno(), os.strerror(ctypes.get_errno()))
    return r
fd = check(libc.socket(40, 1, 0))
addr = struct.pack("=BBHII", 12, 40, 0, 4000, 0xFFFFFFFF)
check(libc.bind(fd, addr, len(addr))); check(libc.listen(fd, 16))
def pump(read, write, done):
    try:
        while data := read(65536):
            while data: data = data[write(data):]
    except OSError: pass
    done()
def serve(c):
    try: s = socket.create_connection(("127.0.0.1", 22))
    except OSError: os.close(c); return
    t = threading.Thread(target=pump, args=(lambda n: os.read(c, n), s.send, lambda: s.shutdown(1)), daemon=True); t.start()
    pump(s.recv, lambda d: os.write(c, d), lambda: libc.shutdown(c, 2)); t.join(5); s.close(); os.close(c)
while True: threading.Thread(target=serve, args=(check(libc.accept(fd, None, None)),), daemon=True).start()
