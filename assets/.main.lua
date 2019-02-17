application:setLogicalDimensions(480, 800)
application:setOrientation(Application.LANDSCAPE_LEFT)
application:setScaleMode("letterbox")

local alertDialog = AlertDialog.new("Instructions", "Welcome.\nPush the cheese to the opponent's side by tapping on your side.\nThe score is read from red side then blue side.\nGood luck!", "Yep", "Yep", "Yep")

local function onComplete(event)
	print(event.buttonIndex, event.buttonText)
end

alertDialog:addEventListener(Event.COMPLETE, onComplete)
alertDialog:show()

maxWidth = application:getContentWidth()
maxHeight = application:getContentHeight()

local font = Font.new("MajorMonoDisplay-Regular.txt", "MajorMonoDisplay-Regular.png")

local bg = Bitmap.new(Texture.new("background.png"))
bg:setAnchorPoint(0.5, 0.5)
bg:setPosition(maxWidth/2, maxHeight/2)
stage:addChild(bg)

require "camera"
Camera.texture = Texture.new(nil,200,200)
cw,ch = Camera.start(Camera.texture)
Camera.stop()

Camera.texture = Texture.new(nil,cw,ch,true)
cw,ch = Camera.start(Camera.texture)
local ball = Bitmap.new(Camera.texture)
ball:setScale(0.1,0.1)
--local ball = Bitmap.new(Texture.new("cheese.png"))
ball.xdirection = 1
ball.ydirection = 1
ball.xspeed = 15
ball.yspeed = 4.3
stage:addChild(ball)

redScore = 0
blueScore = 0
oneAll = false
twoAll = false

local textfield = TextField.new(font, "Points")
stage:addChild(textfield)

textfield:setText("points")		-- change the text
textfield:setAnchorPoint(0.5,0.5)
textfield:setPosition(maxWidth/2,60)
stage:addChild(textfield)

local bluetextfield = TextField.new(font, "Points")
stage:addChild(bluetextfield)

bluetextfield:setText("points")		-- change the text
bluetextfield:setAnchorPoint(0.5,0.5)
bluetextfield:setPosition(maxWidth/2 + 100,60)
stage:addChild(bluetextfield)

ball:setX(maxWidth/2)

function delay(seconds)
local startTime = os.timer()
while (os.timer() - startTime) < seconds do
--Nothing
end
end

function onEnterFrame(event)
    local x = ball:getX()
    local y = ball:getY()

	ball:setAnchorPoint(0.5,0.5)
    
    ball:setY(maxHeight/2)
	
	if x < 0 + ball:getWidth()/2 then
		ball:setX(maxWidth/2)
		blueScore += 1
		if redScore == 1 and blueScore == 1 then
			oneAll = true
			local sound = Sound.new("oneAll.mp3")
			local channel = sound:play()
		elseif redScore == 2 and blueScore == 2 then
			twoAll = true
			local sound = Sound.new("twoAll.mp3")
			local channel = sound:play()
			end
		if oneAll == false and twoAll == false then
			if redScore == 0 then
				local sound = Sound.new("nil.mp3")
				local channel = sound:play()
			elseif redScore == 1 then
				local sound = Sound.new("one.mp3")
				local channel = sound:play()
			elseif redScore == 2 then
				local sound = Sound.new("two.mp3")
				local channel = sound:play()
				end
			delay(1)
			if blueScore == 1 then
				local sound = Sound.new("one.mp3")
				local channel = sound:play()
			elseif blueScore == 2 then
				local sound = Sound.new("two.mp3")
				local channel = sound:play()
				end
			end
		end

	if x > 800 - ball:getWidth()/2 then
		print(x)
		ball:setX(maxWidth/2)
		redScore += 1
		if redScore == 1 and blueScore == 1 then
			oneAll = true
			local sound = Sound.new("oneAll.mp3")
			local channel = sound:play()
		elseif redScore == 2 and blueScore == 2 then
			twoAll = true
			local sound = Sound.new("twoAll.mp3")
			local channel = sound:play()
			end
		if oneAll == false and twoAll == false then
			if redScore == 1 then
				local sound = Sound.new("one.mp3")
				local channel = sound:play()
			elseif redScore == 2 then
				local sound = Sound.new("two.mp3")
				local channel = sound:play()
				end
			delay(1)
			if blueScore == 0 then
				local sound = Sound.new("nil.mp3")
				local channel = sound:play()
			elseif blueScore == 1 then
				local sound = Sound.new("one.mp3")
				local channel = sound:play()
			elseif blueScore == 2 then
				local sound = Sound.new("two.mp3")
				local channel = sound:play()
				end
			end
		end
	
	print(redScore)
	print(blueScore)
	if blueScore >= 3 then
		local sound = Sound.new("blueWins.mp3")
		local channel = sound:play()
		local alertDialog = AlertDialog.new("Blue Wins", "Blue Wins", "Damn", "Ok", "Cool")
		local function onComplete(event)
			print(event.buttonIndex, event.buttonText)
		end
		alertDialog:addEventListener(Event.COMPLETE, onComplete)
		alertDialog:show()
		-- after some time --
		--channel:stop()
		blueScore = 0
		redScore = 0
		end
	if redScore >= 3 then
		local sound = Sound.new("redWins.mp3")
		local channel = sound:play()
		local alertDialog = AlertDialog.new("Red Wins", "Red Wins", "Damn", "Ok", "Cool")
		local function onComplete(event)
			print(event.buttonIndex, event.buttonText)
		end
		alertDialog:addEventListener(Event.COMPLETE, onComplete)
		alertDialog:show()
		-- after some time --
		--channel:stop()
		redScore = 0
		blueScore = 0
		end
	textfield:setText(redScore)-- change the text
	bluetextfield:setText(blueScore)-- change the text
	oneAll = false
	twoAll = false
	end

local function onMouseDown(event)
    print(event.x)
	if event.x < 400 then
		local x = ball:getX()
		local y = ball:getY()
		x += ball.xspeed
		ball:setAnchorPoint(0.5,0.5)
		ball:setX(x)
		ball:setY(maxHeight/2)
		end
	if event.x > 400 then
		local x = ball:getX()
		local y = ball:getY()
		x -= ball.xspeed
		ball:setAnchorPoint(0.5,0.5)
		ball:setX(x)
		ball:setY(maxHeight/2)
		end
end

local function onTouchesMove(event)
	print(event.x)
end

local function printPressure(event)
	print(event.type, event.touch.pressure, event.touch.type)
end
stage:addEventListener(Event.TOUCHES_BEGIN, printPressure)

stage:addEventListener(Event.MOUSE_DOWN, onMouseDown)
stage:addEventListener(Event.TOUCHES_MOVE, onTouchesMove)

stage:addEventListener(Event.ENTER_FRAME, onEnterFrame)

