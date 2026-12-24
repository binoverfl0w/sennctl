-- The headphone popup opens under the bar, centred on the click (github.com/binoverfl0w/sennctl).
hl.window_rule({
	name = "senn-popup",
	match = { class = "^senn-popup$" },
	float = true,
	size = "420 664",
	move = "cursor_x-210 62",
	rounding = 18,
	rounding_power = 2,
})
