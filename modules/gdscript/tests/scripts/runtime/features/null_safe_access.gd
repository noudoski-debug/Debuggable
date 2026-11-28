class Item:
	var size := 3
	func double() -> int:
		return size * 2

func test():
	var item = Item.new()
	var nothing = null
	print(item?.size)
	print(item?.double())
	print(nothing?.size)
	print(nothing?.double())
