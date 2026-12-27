# relay.py — Render free web service
import asyncio, websockets, socket

POOL = ("stratum.zecnero.org", 3334)

async def handle(ws):
    reader, writer = await asyncio.open_connection(*POOL)
    async def ws_to_tcp():
        async for msg in ws:
            writer.write(msg if isinstance(msg, bytes) else msg.encode())
            await writer.drain()
    async def tcp_to_ws():
        while data := await reader.read(4096):
            await ws.send(data)
    await asyncio.gather(ws_to_tcp(), tcp_to_ws())

async def main():
    async with websockets.serve(handle, "0.0.0.0", 10000, ssl=None):
        await asyncio.Future()

asyncio.run(main())
