-- Run from the repository root: lua5.1 tests/game_test.lua
local function equal(actual, expected, label)
	assert(actual == expected, label .. ': expected ' .. tostring(expected) .. ', got ' .. tostring(actual))
end

local function newGame()
	local game = { texts = {}, played = {}, pending = {}, alerts = {} }
	-- At this width, eight taps reach the scoring line and nine cross it.
	local env = setmetatable({
		display = {
			contentCenterX = 152, contentCenterY = 80, contentWidth = 304,
			actualContentWidth = 304, actualContentHeight = 160, screenOriginX = 0,
			setStatusBar = function() end,
			newImageRect = function(asset, width)
				if asset == 'assets/cheese.png' then
					game.cheese = { width = width }
					return game.cheese
				end
				equal(asset, 'assets/background.png', 'background asset')
				return { addEventListener = function(_, event, handler)
					equal(event, 'touch', 'listener event')
					game.touch = handler
				end }
			end,
			newText = function(text)
				local label = { text = text, setFillColor = function() end }
				table.insert(game.texts, label)
				return label
			end,
		},
		audio = {
			loadSound = function(asset) return asset end,
			play = function(asset) table.insert(game.played, asset) end,
		},
		timer = { performWithDelay = function(delay, handler)
			table.insert(game.pending, { delay = delay, run = handler })
		end },
		native = { showAlert = function(title, _, buttons, handler)
			table.insert(game.alerts, { title = title, buttons = buttons, dismiss = handler })
		end },
	}, { __index = _G })
	setfenv(assert(loadfile('main.lua')), env)()
	function game:tap(side, times, phase)
		local x = side == 'red' and 20 or 280
		for _ = 1, times or 1 do
			self.touch({ phase = phase or 'began', x = x })
		end
	end
	function game:score(red, blue)
		equal(self.texts[1].text, tostring(red), 'red score')
		equal(self.texts[2].text, tostring(blue), 'blue score')
	end
	function game:flushTimers()
		while #self.pending > 0 do
			table.remove(self.pending, 1).run()
		end
	end
	return game
end

local count = 0
local function test(name, run)
	run(newGame())
	count = count + 1
	print('PASS ' .. name)
end

test('starts centered at zero with instructions', function(game)
	game:score(0, 0)
	equal(game.cheese.x, 152, 'starting cheese x')
	equal(game.alerts[1].title, 'Instructions', 'starting alert')
end)

test('only began moves the cheese, in opposite directions', function(game)
	for _, phase in ipairs({ 'moved', 'ended', 'cancelled' }) do
		game:tap('red', 1, phase)
	end
	equal(game.cheese.x, 152, 'cheese x after non-began events')
	game:tap('red')
	equal(game.cheese.x, 167, 'cheese x after red tap')
	game:tap('blue')
	equal(game.cheese.x, 152, 'cheese x after blue tap')
end)

for _, side in ipairs({ 'red', 'blue' }) do
	test(side .. ' scores only after crossing the edge', function(game)
		game:tap(side, 8)
		equal(game.cheese.x, side == 'red' and 272 or 32, 'cheese x at scoring line')
		game:score(0, 0)
		game:tap(side)
		game:score(side == 'red' and 1 or 0, side == 'blue' and 1 or 0)
		equal(game.cheese.x, 152, 'cheese x after goal')
	end)
end

test('reads the red score before the delayed blue score', function(game)
	game:tap('blue', 9)
	equal(#game.played, 1, 'clips before timer')
	equal(game.played[1], 'assets/nil.mp3', 'red score clip')
	equal(#game.pending, 1, 'pending score timers')
	equal(game.pending[1].delay, 1000, 'blue score delay')
	game:flushTimers()
	equal(#game.played, 2, 'clips after timer')
	equal(game.played[2], 'assets/one.mp3', 'blue score clip')
end)

test('announces one-all and two-all without a delayed clip', function(game)
	for i, clip in ipairs({ 'oneAll', 'twoAll' }) do
		game:tap('red', 9)
		game:flushTimers()
		local before = #game.played
		game:tap('blue', 9)
		game:score(i, i)
		equal(game.played[before + 1], 'assets/' .. clip .. '.mp3', 'tied score clip')
		equal(#game.played, before + 1, 'clips for a tie')
		equal(#game.pending, 0, 'pending timers for a tie')
	end
end)

for _, side in ipairs({ 'red', 'blue' }) do
	test(side .. ' wins at three and dismissal starts a new match', function(game)
		game:tap(side, 18)
		game:flushTimers()
		equal(#game.alerts, 1, 'alert count before third goal')
		game:tap(side, 9)
		game:score(side == 'red' and 3 or 0, side == 'blue' and 3 or 0)
		equal(#game.alerts, 2, 'alert count at winning goal')
		local alert = game.alerts[2]
		equal(alert.title, side == 'red' and 'Red Wins' or 'Blue Wins', 'win alert title')
		equal(alert.buttons[1], 'OK', 'dismiss button')
		equal(game.played[#game.played], 'assets/' .. side .. 'Wins.mp3', 'winner audio')
		equal(#game.pending, 0, 'pending timers at game over')
		alert.dismiss()
		game:score(0, 0)
		equal(game.cheese.x, 152, 'cheese x after reset')
		game:tap(side, 9)
		game:score(side == 'red' and 1 or 0, side == 'blue' and 1 or 0)
		equal(#game.alerts, 2, 'alert count in the new match')
	end)
end

print(count .. ' tests passed')
