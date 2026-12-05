import test from "node:test"
import assert from "node:assert/strict"
import { keep } from "../../home/.config/quickshell/torus/games/favs.mjs"

const list = [{ path: "/a", fav: false }, { path: "/b", fav: true }]

test("a star set while the list loads stays", () => {
    assert.deepEqual(keep({ "/a": true }, { "/a": 5000 }, list, 4800), { "/a": true })
})
test("a star the list already has is dropped", () => {
    assert.deepEqual(keep({ "/b": true }, { "/b": 5000 }, list, 4800), {})
})
test("an old star the list does not have is dropped", () => {
    assert.deepEqual(keep({ "/a": true }, { "/a": 1000 }, list, 4800), {})
})
test("a star without a time, and a clip that is gone, are dropped", () => {
    assert.deepEqual(keep({ "/a": true, "/gone": true }, { "/gone": 5000 }, list, 4800), {})
})
