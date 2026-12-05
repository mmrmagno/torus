export function keep(favs, at, list, started) {
    const out = {}
    for (const c of list)
        if (favs[c.path] !== undefined && favs[c.path] !== c.fav && (at[c.path] || 0) > started - 1000)
            out[c.path] = favs[c.path]
    return out
}
