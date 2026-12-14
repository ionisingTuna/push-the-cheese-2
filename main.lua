-----------------------------------------------------------------------------------------
--
-- main.lua
--
-- Push The Cheese 2
--
-- Two players, one device. Each player taps their own half of the screen to
-- shove the cheese toward the opponent's edge. Get the cheese past the
-- opponent's edge to score. The score is read aloud, red side first.
-- First to 3 wins.
--
-- Ported from the original Gideros prototype (previously assets/.main.lua)
-- to Solar2D (the open-source Corona SDK successor).
--
-----------------------------------------------------------------------------------------

-- hide the status bar
display.setStatusBar( display.HiddenStatusBar )

-----------------------------------------------------------------------------------------
-- constants
-----------------------------------------------------------------------------------------

local WIN_SCORE = 3
local PUSH_STEP = 15          -- pixels the cheese moves per tap
local CHEESE_SIZE = 64

local centerX = display.contentCenterX
local centerY = display.contentCenterY
local leftEdge = display.screenOriginX
local rightEdge = display.contentWidth - display.screenOriginX

-----------------------------------------------------------------------------------------
-- sounds
-----------------------------------------------------------------------------------------

local sounds = {
	nilScore = audio.loadSound( "assets/nil.mp3" ),
	one = audio.loadSound( "assets/one.mp3" ),
	two = audio.loadSound( "assets/two.mp3" ),
	oneAll = audio.loadSound( "assets/oneAll.mp3" ),
	twoAll = audio.loadSound( "assets/twoAll.mp3" ),
	redWins = audio.loadSound( "assets/redWins.mp3" ),
	blueWins = audio.loadSound( "assets/blueWins.mp3" ),
}

local function scoreSound( score )
	if score == 1 then
		return sounds.one
	elseif score == 2 then
		return sounds.two
	else
		return sounds.nilScore
	end
end

-----------------------------------------------------------------------------------------
-- scene
-----------------------------------------------------------------------------------------

local background = display.newImageRect( "assets/background.png", display.actualContentWidth, display.actualContentHeight )
background.x = centerX
background.y = centerY

local font = "assets/MajorMonoDisplay-Regular.ttf"

local redText = display.newText( "0", display.contentWidth * 0.25, 60, font, 48 )
redText:setFillColor( 1, 0.25, 0.25 )

local blueText = display.newText( "0", display.contentWidth * 0.75, 60, font, 48 )
blueText:setFillColor( 0.25, 0.4, 1 )

local cheese = display.newImageRect( "assets/cheese.png", CHEESE_SIZE, CHEESE_SIZE )
cheese.x = centerX
cheese.y = centerY

-----------------------------------------------------------------------------------------
-- game state
-----------------------------------------------------------------------------------------

local redScore = 0
local blueScore = 0

local function updateScoreboard()
	redText.text = tostring( redScore )
	blueText.text = tostring( blueScore )
end

-- Read the score aloud, red side first, then blue after a beat.
-- A tied score gets its own call ("one all", "two all").
local function announceScore()
	if redScore == 1 and blueScore == 1 then
		audio.play( sounds.oneAll )
	elseif redScore == 2 and blueScore == 2 then
		audio.play( sounds.twoAll )
	else
		audio.play( scoreSound( redScore ) )
		timer.performWithDelay( 1000, function()
			audio.play( scoreSound( blueScore ) )
		end )
	end
end

local function resetGame()
	redScore = 0
	blueScore = 0
	cheese.x = centerX
	updateScoreboard()
end

local function onWinAlert( winner )
	audio.play( sounds[winner .. "Wins"] )
	native.showAlert( winner:sub( 1, 1 ):upper() .. winner:sub( 2 ) .. " Wins", winner:sub( 1, 1 ):upper() .. winner:sub( 2 ) .. " Wins", { "OK" }, function()
		resetGame()
	end )
end

-- side: "red" scored (cheese passed the right edge) or "blue" (left edge)
local function goal( side )
	if side == "red" then
		redScore = redScore + 1
	else
		blueScore = blueScore + 1
	end
	cheese.x = centerX
	updateScoreboard()

	if redScore >= WIN_SCORE then
		onWinAlert( "red" )
	elseif blueScore >= WIN_SCORE then
		onWinAlert( "blue" )
	else
		announceScore()
	end
end

local function pushCheese( direction )
	cheese.x = cheese.x + direction * PUSH_STEP

	if cheese.x > rightEdge - cheese.width / 2 then
		goal( "red" )
	elseif cheese.x < leftEdge + cheese.width / 2 then
		goal( "blue" )
	end
end

-- Tap your own half to shove the cheese toward the opponent's edge.
-- Red is on the left and pushes right; blue is on the right and pushes left.
local function onTouch( event )
	if event.phase == "began" then
		if event.x < centerX then
			pushCheese( 1 )
		else
			pushCheese( -1 )
		end
	end
	return true
end

background:addEventListener( "touch", onTouch )

-----------------------------------------------------------------------------------------
-- instructions on first launch
-----------------------------------------------------------------------------------------

native.showAlert( "Instructions", "Welcome.\nPush the cheese to the opponent's side by tapping on your side.\nThe score is read from red side then blue side.\nGood luck!", { "Yep" } )
