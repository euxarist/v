// vtest build: windows
// Windows always builds the bundled `gc.c` from source, so this needs no nested `-prod` build.
// `gc_production_test.v` covers Linux and macOS.

@[c_extern]
fn C.GC_expand_hp(uint) int

@[c_extern]
fn C.GC_gcollect_and_unmap()

fn test_bundled_gc_returns_free_pages() {
	$if gcboehm ? {
		// Grow the free heap space without keeping the address of an object on the stack.
		assert C.GC_expand_hp(uint(32 * 1024 * 1024)) != 0
		C.GC_gcollect_and_unmap()
		assert gc_heap_usage().unmapped_bytes > 0

		// The pages come back when they are needed again.
		mut blocks := [][]u8{}
		for i in 0 .. 48 {
			blocks << []u8{len: 1024 * 1024, init: u8(i)}
		}
		for i, block in blocks {
			assert block[0] == u8(i) && block[block.len - 1] == u8(i)
		}
	}
}
