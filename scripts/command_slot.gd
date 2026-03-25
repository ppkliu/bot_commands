extends Area2D
class_name CommandSlot

var attached_block: CommandBlock = null

func is_empty() -> bool:
	return attached_block == null

func attach_block(block: CommandBlock):
	attached_block = block
	block.current_slot = self
	block.global_position = global_position

func detach_block() -> CommandBlock:
	var block = attached_block
	if block:
		block.current_slot = null
		attached_block = null
	return block

func clear():
	if attached_block:
		attached_block.queue_free()
		attached_block = null
