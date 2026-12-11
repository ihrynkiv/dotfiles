-- App Manager Module
-- Handles application launching, focusing, and window management

local app_manager = {}

-- Utility: Move mouse to window center
local function centerMouse(win)
	if win then
		local frame = win:frame()
		local center = hs.geometry.rectMidPoint(frame)
		hs.mouse.absolutePosition(center)
	end
end

-- Core logic to move/focus/launch app
local function handleApp(appName)
	local focusedWindow = hs.window.focusedWindow()
	local mousePos = hs.mouse.absolutePosition()
	local targetScreen = focusedWindow and focusedWindow:screen() or hs.screen.mainScreen():closestToPoint(mousePos)

	local app = hs.application.get(appName)

	local function focusAndMove(win)
		if win then
			win:focus()
			centerMouse(win)
		end
	end

	if app and app:isRunning() and app:mainWindow() then
		focusAndMove(app:mainWindow())
		return
	end

	-- Not running, or running with no window: "open" launches or reopens it,
	-- the same as the terminal command
	local flag = appName:find("%.") and "-b" or "-a"
	hs.execute('/usr/bin/open ' .. flag .. ' "' .. appName .. '"')

	hs.timer.doAfter(1, function()
		local launchedApp = hs.application.get(appName)
		if launchedApp then
			focusAndMove(launchedApp:mainWindow())
		end
	end)
end

-- App list with hotkeys
local apps = {
	A = "Claude",
	B = "Dia",
	C = "Visual Studio Code",
	D = "Telegram",
	I = "IntelliJ IDEA",
	T = "Ghostty",
	M = "rocks.spotifast.Spotifast",
	S = "Slack",
	O = "Obsidian",
	P = "Postman",
	Z = "us.zoom.xos",
}

function app_manager.init(hyper)
	-- Bind hotkeys for app launching
	for key, appName in pairs(apps) do
		hs.hotkey.bind(hyper, key, function()
			handleApp(appName, false)
		end)
	end
end

function app_manager.centerMouse(win)
	centerMouse(win)
end

return app_manager
