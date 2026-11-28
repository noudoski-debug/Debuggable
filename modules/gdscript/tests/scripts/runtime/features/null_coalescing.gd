func get_value():
	return null

func test():
	var a = null
	var b = 5
	print(a ?? b)
	print(b ?? 7)
	print(get_value() ?? "default")
