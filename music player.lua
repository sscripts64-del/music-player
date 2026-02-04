local RunService = game:GetService("RunService")

-- =======================
-- ====== SERVIDOR ======
-- =======================
if RunService:IsServer() then
	local car = script.Parent

	local sound = car:FindFirstChild("CarMusic") or Instance.new("Sound")
	sound.Name = "CarMusic"
	sound.Looped = true
	sound.Volume = 5
	sound.Parent = car

	local event = car:FindFirstChild("MusicEvent") or Instance.new("RemoteEvent")
	event.Name = "MusicEvent"
	event.Parent = car

	event.OnServerEvent:Connect(function(player, action, value)
		if action == "Play" then
			sound.SoundId = "rbxassetid://" .. value
			sound:Play()
		elseif action == "Stop" then
			sound:Stop()
		elseif action == "Volume" then
			sound.Volume = math.clamp(value, 0, 10)
		end
	end)
end

-- =======================
-- ====== CLIENTE =======
-- =======================
if RunService:IsClient() then
	local player = game.Players.LocalPlayer
	local car = script.Parent
	local event = car:WaitForChild("MusicEvent")

	local gui = Instance.new("ScreenGui", player.PlayerGui)
	gui.ResetOnSpawn = false

	-- BOTÓN +
	local open = Instance.new("TextButton", gui)
	open.Size = UDim2.fromOffset(50,50)
	open.Position = UDim2.fromScale(0.05,0.5)
	open.Text = "+"
	Instance.new("UICorner", open).CornerRadius = UDim.new(1,0)

	-- MAIN
	local main = Instance.new("Frame", gui)
	main.Size = UDim2.fromOffset(260,200)
	main.Position = UDim2.fromScale(0.5,0.5)
	main.AnchorPoint = Vector2.new(0.5,0.5)
	main.BackgroundTransparency = 0.3
	main.Visible = false
	Instance.new("UICorner", main).CornerRadius = UDim.new(0,20)

	local title = Instance.new("TextLabel", main)
	title.Size = UDim2.new(1,0,0,40)
	title.Text = "Music Player"
	title.BackgroundTransparency = 1

	local idBox = Instance.new("TextBox", main)
	idBox.PlaceholderText = "ID de canción"
	idBox.Size = UDim2.new(0.9,0,0,35)
	idBox.Position = UDim2.fromScale(0.05,0.3)
	idBox.Parent = main

	local play = Instance.new("TextButton", main)
	play.Text = "Play"
	play.Size = UDim2.new(0.4,0,0,35)
	play.Position = UDim2.fromScale(0.05,0.55)
	play.Parent = main
	Instance.new("UICorner", play)

	local stop = Instance.new("TextButton", main)
	stop.Text = "Stop"
	stop.Size = UDim2.new(0.4,0,0,35)
	stop.Position = UDim2.fromScale(0.55,0.55)
	stop.Parent = main
	Instance.new("UICorner", stop)

	local volume = Instance.new("TextBox", main)
	volume.PlaceholderText = "Volumen 0-10"
	volume.Size = UDim2.new(0.9,0,0,30)
	volume.Position = UDim2.fromScale(0.05,0.8)
	volume.Parent = main

	open.MouseButton1Click:Connect(function()
		main.Visible = not main.Visible
	end)

	local function inCar()
		local char = player.Character
		local hum = char and char:FindFirstChild("Humanoid")
		return hum and hum.SeatPart and hum.SeatPart:IsDescendantOf(car)
	end

	play.MouseButton1Click:Connect(function()
		if inCar() then
			event:FireServer("Play", idBox.Text)
		end
	end)

	stop.MouseButton1Click:Connect(function()
		if inCar() then
			event:FireServer("Stop")
		end
	end)

	volume.FocusLost:Connect(function()
		if inCar() then
			local v = tonumber(volume.Text)
			if v then
				event:FireServer("Volume", v)
			end
		end
	end)
end
