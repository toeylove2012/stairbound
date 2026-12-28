class_name SB
extends RefCounted
# ---------- what JavaScript does and GDScript does another way ----------
# Mulberry32, the same numbers as rng.js. Called with true it only tells where it stands (rng.state() in JavaScript).
static func createSeededRng(s = 1) -> Variant:
	var at := [int(s) & 0xFFFFFFFF]
	return func(peek = false):
		if peek: return at[0]
		var a: int = (at[0] + 0x6D2B79F5) & 0xFFFFFFFF
		at[0] = a
		var t: int = ((a ^ (a >> 15)) * (1 | a)) & 0xFFFFFFFF
		t = ((t + (((t ^ (t >> 7)) * (61 | t)) & 0xFFFFFFFF)) & 0xFFFFFFFF) ^ t
		return float((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0
static func __rngState(r) -> Variant: return r.call(true)
static func __endNote(t, own) -> Variant:
	var l = t.substr(t.length() - 1)
	return t.substr(0, t.length() - 1) + " (" + own + ")" + l if l == "." or l == "!" else t
static func __ownWorld(i) -> Variant:
	for k in ["nv_", "mc_", "gs_", "clk_", "gls_", "chf_", "cnd_"]:
		if i.begins_with(k): return true
	return false
static func __deep(d) -> Variant: return d.duplicate(true) if d is Dictionary else null
static func __drop(d, k): d.erase(k)
# JSON gives every number as a float: whole ones become ints
static func ints(v) -> Variant:
	if v is float: return int(v) if v == floor(v) else v
	if v is Dictionary:
		for k in v: v[k] = ints(v[k])
	elif v is Array:
		for i in v.size(): v[i] = ints(v[i])
	return v
static func T(v) -> bool:
	match typeof(v):
		TYPE_NIL: return false
		TYPE_BOOL: return v
		TYPE_INT, TYPE_FLOAT: return v != 0
		TYPE_STRING: return v != ""
	return true
static func S(v) -> String:
	if v is String: return v
	if v == null: return "undefined"
	if v is float and v == floor(v): return str(int(v))
	return str(v)
static func _isnum(v) -> bool: return v is int or v is float
static func _isint(v) -> bool: return v is int or (v is float and v == floor(v))
static func _num(v) -> Variant:
	if v is String: return ints(float(v))
	return int(v) if v is bool else v
static func _eq(a, b) -> bool:
	var x := typeof(a); var y := typeof(b)
	if x == TYPE_DICTIONARY or x == TYPE_ARRAY: return is_same(a, b)
	if x == y: return a == b
	return (x == TYPE_INT or x == TYPE_FLOAT) and (y == TYPE_INT or y == TYPE_FLOAT) and a == b
static func _lt(a, b) -> bool: return a != null and b != null and a < b
static func _gt(a, b) -> bool: return a != null and b != null and a > b
static func _le(a, b) -> bool: return a != null and b != null and a <= b
static func _ge(a, b) -> bool: return a != null and b != null and a >= b
static func _at(o, k) -> Variant:
	if o is Array: return o[k] if k != null and k >= 0 and k < o.size() else null
	if o is Dictionary: return o.get(k)
	return null
static func _opt(o, k) -> Variant: return o.get(k) if o != null else null
static func _inc(o, k, d, post) -> Variant:
	var was = o[k]
	o[k] = was + d
	return was if post else was + d
static func _setk(o, k, v) -> Variant:
	o[k] = v
	return v
static func _and(a, b) -> Variant: return b if T(a) else a
static func _or(a, b) -> Variant: return a if T(a) else b
static func _nn(a, b) -> Variant: return a if a != null else b
static func _andL(a, b) -> Variant: return b.call() if T(a) else a
static func _orL(a, b) -> Variant: return a if T(a) else b.call()
static func _nnL(a, b) -> Variant: return a if a != null else b.call()
static func _arr(a) -> Variant:
	if a is Dictionary: return a.keys()
	return a.duplicate()
static func _it(a) -> Variant: return a
static func _mkset(a) -> Variant:
	var d := {}
	for x in a: d[x] = true
	return d
static func _entries(o) -> Variant:
	var r := []
	for k in o: r.append([k, o[k]])
	return r
static func _merge(l) -> Variant:
	var d := {}
	for x in l:
		if x is Dictionary: d.merge(x, true)
	return d
static func _assign(t, l) -> Variant:
	for x in l:
		if x is Dictionary: t.merge(x, true)
	return t
static func _slice(a, i, j = null) -> Variant:
	if a is String: return a.substr(i, -1 if j == null else j - i)
	return a.slice(i) if j == null else a.slice(i, j)
static func _splice(a, i, n, add) -> Variant:
	var out = a.slice(i, min(a.size(), i + n))
	for k in out.size(): a.remove_at(i)
	for k in add.size(): a.insert(i + k, add[k])
	return out
static func _index(a, v) -> int:
	if not (v is Dictionary): return a.find(v)
	for i in a.size():
		if is_same(a[i], v): return i
	return -1
static func _has(a, v) -> bool:
	if a is String: return a.contains(v)
	return a.has(v) if not (v is Dictionary) else _index(a, v) >= 0
static func _join(a, s) -> Variant: return s.join(PackedStringArray(a.map(S)))
static func _split(a, s) -> Variant: return Array(a.split(s))
static func _mina(a) -> Variant: return a.min() if a.size() else INF
static func _maxa(a) -> Variant: return a.max() if a.size() else -INF
static func _find(a, f) -> Variant:
	for x in a:
		if T(f.call(x)): return x
	return null
static func _findi(a, f) -> Variant:
	for i in a.size():
		if T(f.call(a[i], i)): return a[i]
	return null
static func _findIndex(a, f) -> int:
	for i in a.size():
		if T(f.call(a[i])): return i
	return -1
static func _findIndexi(a, f) -> int:
	for i in a.size():
		if T(f.call(a[i], i)): return i
	return -1
static func _mapi(a, f) -> Variant:
	var r := []
	for i in a.size(): r.append(f.call(a[i], i))
	return r
static func _filteri(a, f) -> Variant:
	var r := []
	for i in a.size():
		if T(f.call(a[i], i)): r.append(a[i])
	return r
static func _somei(a, f) -> bool:
	for i in a.size():
		if T(f.call(a[i], i)): return true
	return false
static func _everyi(a, f) -> bool:
	for i in a.size():
		if not T(f.call(a[i], i)): return false
	return true
static func _each(a, f):
	for x in a: f.call(x)
static func _eachi(a, f):
	for i in a.size(): f.call(a[i], i)
static func _flatMap(a, f) -> Variant:
	var r := []
	for x in a:
		var v = f.call(x)
		if v is Array: r.append_array(v)
		else: r.append(v)
	return r
static func _sort(a, f = null) -> Variant: # stable, like JavaScript (sort_custom is not)
	for i in range(1, a.size()):
		var x = a[i]; var j = i - 1
		while j >= 0 and ((f.call(a[j], x) > 0) if f != null else (a[j] > x)):
			a[j + 1] = a[j]; j -= 1
		a[j + 1] = x
	return a
static func _reverse(a) -> Variant:
	a.reverse()
	return a
