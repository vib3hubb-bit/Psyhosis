print("Hello world, from server!")

--@diagnostic disable-next-line
local Pathfinding = require(script.Parent.Pathfinding)
local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	warn("Player added: " .. player.Name)
	player.CharacterAdded:Connect(function(character)
		warn("Character added for " .. player.Name)
		-- Wait a bit for the character to load
		task.wait(1)
		warn("Starting to follow " .. player.Name)
		Pathfinding:FollowPlayer(player)
	end)
end)
