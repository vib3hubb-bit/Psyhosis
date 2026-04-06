    -- Pathfinding system for the "Dummy" model
-- This module provides pathfinding functionality using Roblox's PathfindingService

local PathfindingService = game:GetService("PathfindingService")
local Workspace = game:GetService("Workspace")

local Pathfinding = {}

-- Function to make the Dummy continuously follow a player
-- @param player: Player - The player to follow
function Pathfinding:FollowPlayer(player)
	warn("Pathfinding: Starting to follow player: " .. player.Name)
	if not player or not player:IsA("Player") then
		warn("Invalid player provided")
		return false
	end

	local dummy = Workspace:FindFirstChild("Dummy")
	if not dummy then
		warn("Dummy model not found in Workspace")
		return false
	end

	local humanoid = dummy:FindFirstChild("Humanoid")
	if not humanoid then
		warn("Dummy model does not have a Humanoid")
		return false
	end

	local humanoidRootPart = dummy:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		warn("Dummy model does not have a HumanoidRootPart")
		return false
	end

	warn("Dummy found with Humanoid and HumanoidRootPart")

	-- Follow loop
	while true do
		local character = player.Character
		if not character then
			warn("Player does not have a character, stopping follow")
			break
		end

		local targetPosition = character.HumanoidRootPart and character.HumanoidRootPart.Position
		if not targetPosition then
			warn("Player's character does not have a HumanoidRootPart, stopping follow")
			break
		end

		-- Check if close enough
		local distance = (humanoidRootPart.Position - targetPosition).Magnitude
		if distance < 5 then  -- Within 5 studs, stop moving
			task.wait(1)  -- Wait before checking again
			continue
		end

		-- Create a path
		local path = PathfindingService:CreatePath({
			AgentRadius = 2,
			AgentHeight = 5,
			AgentCanJump = true,
			AgentCanClimb = true
		})

		-- Compute the path
		path:ComputeAsync(humanoidRootPart.Position, targetPosition)

		if path.Status ~= Enum.PathStatus.Success then
			warn("Path computation failed: " .. tostring(path.Status))
			task.wait(1)  -- Wait before retrying
			continue
		end

		local waypoints = path:GetWaypoints()
		if #waypoints == 0 then
			task.wait(1)
			continue
		end

		-- Move to first waypoint
		humanoid:MoveTo(waypoints[1].Position)

		-- Wait a bit before recalculating
		task.wait(0.5)
	end

	warn("Stopped following player")
	return true
end

-- Function to move the Dummy model to a player's position
-- @param player: Player - The player to pathfind to
function Pathfinding:MoveDummyToPlayer(player)
	warn("Pathfinding: Attempting to move Dummy to player: " .. player.Name)
	if not player or not player:IsA("Player") then
		warn("Invalid player provided")
		return false
	end

	local character = player.Character
	if not character then
		warn("Player does not have a character")
		return false
	end

	local targetPosition = character.HumanoidRootPart and character.HumanoidRootPart.Position
	if not targetPosition then
		warn("Player's character does not have a HumanoidRootPart")
		return false
	end

	warn("Target position: " .. tostring(targetPosition))

	local dummy = Workspace:FindFirstChild("Dummy")
	if not dummy then
		warn("Dummy model not found in Workspace")
		return false
	end

	local humanoid = dummy:FindFirstChild("Humanoid")
	if not humanoid then
		warn("Dummy model does not have a Humanoid")
		return false
	end

	local humanoidRootPart = dummy:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		warn("Dummy model does not have a HumanoidRootPart")
		return false
	end

	warn("Dummy found with Humanoid and HumanoidRootPart")

	-- Create a path
	local path = PathfindingService:CreatePath({
		AgentRadius = 2,  -- Adjust based on Dummy's size
		AgentHeight = 5,
		AgentCanJump = true,
		AgentCanClimb = true
	})

	-- Compute the path
	path:ComputeAsync(humanoidRootPart.Position, targetPosition)

	if path.Status ~= Enum.PathStatus.Success then
		warn("Path computation failed: " .. tostring(path.Status))
		return false
	end

	print("Path computed successfully with " .. #path:GetWaypoints() .. " waypoints")

	-- Get waypoints
	local waypoints = path:GetWaypoints()

	-- Move along the path
	for i, waypoint in ipairs(waypoints) do
		print("Moving to waypoint " .. i .. ": " .. tostring(waypoint.Position))
		humanoid:MoveTo(waypoint.Position)
		if i < #waypoints then
			local success = humanoid.MoveToFinished:Wait()
			if not success then
				warn("Failed to reach waypoint " .. i)
			end
		end
	end

	print("Dummy reached the player")
	return true
end

-- Example usage: Move Dummy to a player's position
-- local Players = game:GetService("Players")
-- Pathfinding:MoveDummyToPlayer(Players:GetPlayerFromCharacter(someCharacter))

return Pathfinding