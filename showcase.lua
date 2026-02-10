-- this is a showcase for my hiddendevs application, it has m1 code and ability code for 1 survivor and 1 killer, 3 abilities each, ive removed some unneeded code and removed the variables just for this showcase.

-- m1 cooldown code

local function M1Debounce(player, isFinisher, duration)
	if isFinisher then
		player:SetAttribute("Finisher", true)
		task.delay(duration, function()
			player:SetAttribute("Finisher", nil)
		end)
	else
		player:SetAttribute("M1D", true)
		game.ReplicatedStorage.Core:FireClient(player, "Cooldown", "LMB", duration)
		task.delay(duration, function()
			player:SetAttribute("M1D", nil)
		end)
	end
end

-- poison status effect

local function poison(dur, target)
	for i=1,dur do
		target.Character.Humanoid:TakeDamage(1)
		task.wait(1)
	end
end

-- burning status effect

local function burning(dur, target)
	for i=1,dur do
		target.Character.Humanoid:TakeDamage(2)
		task.wait(1)
	end
end

-- slowness status effect

local function slowness(dur, target)
	target.Character.Humanoid.WalkSpeed = game.ServerStorage.Characters[target.Survivor.Value].SprintingSpeed.Value - 10

	task.delay(dur, function()
		target.Character.Humanoid.WalkSpeed = game.ServerStorage.Characters[target.Survivor.Value].SprintingSpeed.Value
	end)
end

-- blindness status effect

local function blindness(dur, target)
	game.ReplicatedStorage.Core:FireClient(target, "Blind", dur, 13, true)

	task.delay(dur, function()
		game.ReplicatedStorage.Core:FireClient(target, "Blind", 0, 0, false)
	end)
end

-- code to handle the m1

local function HandleM1(player)
	if player:GetAttribute("Finisher") then return end
	if player:GetAttribute("M1D") then return end

	-- if the player isnt in a finisher or they are on cooldown then stop the m1

	local char = player.Character
	if not char then return end

	-- if character not found then stop the m1

	local humanoid = char:FindFirstChild("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then return end

	-- if humanoid or rootpart not found then stop the m1

	local killerFolder = ServerStorage.Characters:FindFirstChild(player.Killer.Value)
	local skinFolder = killerFolder and killerFolder:FindFirstChild(player.KillerSkin.Value)
	if not killerFolder or not skinFolder then return end

	-- if killerfolder or skinfolder not found then stop the m1

	M1Debounce(player, false, killerFolder.MouseOneCooldown.Value)

	-- apply m1 cooldown

	local track = humanoid.Animator:LoadAnimation(skinFolder.AttackAnimation)
	track:Play()

	-- play m1 animation

	local swing = skinFolder.Swing:Clone()
	swing.Parent = root
	swing:Play()
	Debris:AddItem(swing, swing.TimeLength)

	-- add m1 sound

	local range = killerFolder.MouseOneRange.Value
	local hitDebounce = {}
	local duration = 0.25
	local startTime = tick()

	-- get the range, set the duration, set the starttime, and create a table to store hit players

	-- play m1 sound

	local function playHitSound()
		local hit = skinFolder.Hit:Clone()
		hit.Parent = root
		hit:Play()
		Debris:AddItem(hit, hit.TimeLength)
	end

	-- play finisher sound

	local function playFinishSound()
		local hit = skinFolder.Finish:Clone()
		hit.Parent = root
		hit:Play()
		Debris:AddItem(hit, hit.TimeLength)
	end

	-- add the hitbox visualizer

	local visualHitbox = Instance.new("Part")
	visualHitbox.Size = Vector3.new(7, 8, range)
	visualHitbox.Anchored = true
	visualHitbox.CanCollide = false
	visualHitbox.CanTouch = false
	visualHitbox.Transparency = 0.5
	visualHitbox.Color = Color3.fromRGB(255, 0, 0)
	visualHitbox.Parent = workspace
	Debris:AddItem(visualHitbox, duration)

	task.spawn(function()
		while tick() - startTime < duration do
			visualHitbox.CFrame = root.CFrame * CFrame.new(0, 0, -range/2)
			for _, enemyPlayer in pairs(players:GetPlayers()) do
				if enemyPlayer == player then continue end
				if hitDebounce[enemyPlayer] then continue end

				-- if enemy player is the player or the player is already hit then skip

				if enemyPlayer.Team == game.Teams.GHOST then continue end

				-- if player is a ghost then skip

				local enemyChar = enemyPlayer.Character
				if not enemyChar then continue end
				local enemyHumanoid = enemyChar:FindFirstChild("Humanoid")
				local enemyHRP = enemyChar:FindFirstChild("HumanoidRootPart")
				if not enemyHumanoid or not enemyHRP then continue end
				if enemyHumanoid.Health <= 0 then continue end

				-- if enemy player is dead then skip

				local direction = (enemyHRP.Position - root.Position)
				if direction.Magnitude > range then continue end
				local forward = root.CFrame.LookVector
				local angle = math.acos(forward:Dot(direction.Unit))
				if angle > math.rad(60) then continue end

				-- if enemy player is out of range then skip

				hitDebounce[enemyPlayer] = true

				-- add enemy player to hitdebounce table

				if player.Killer.Value == "Deerhunter" then
					local drill = player.Character:FindFirstChild("Blade")
					if drill then
						if drill:GetAttribute("State") == "Poison" then
							coroutine.wrap(poison)(4, enemyPlayer)
						elseif drill:GetAttribute("State") == "Fire" then
							coroutine.wrap(burning)(3, enemyPlayer)
						elseif drill:GetAttribute("State") == "Ice" then
							coroutine.wrap(slowness)(3, enemyPlayer)
						elseif drill:GetAttribute("State") == "Light" then
							coroutine.wrap(blindness)(2, enemyPlayer)
						end
					end
				end

				-- if the player is using deerhunter as their killer check the state then apply a status effect based on that

				if player:GetAttribute("Skinwalker") then
					player.leaderstats.Score.Value += 20
				end

				-- check if the player has a skinwalker attribute, if yes give 20 score

				if enemyPlayer:GetAttribute("Invincible") then
					playHitSound()
					-- if enemy player is invincible then do nothing but the hit sound
				elseif enemyPlayer:GetAttribute("Blocking") then
					enemyPlayer:SetAttribute("Blocking", nil)
					enemyPlayer.leaderstats.Score.Value += 20
					player.WalkingSpeed.Value = killerFolder.WalkingSpeed.Value * 0.7
					player.SprintingSpeed.Value = killerFolder.SprintingSpeed.Value * 0.7
					enemyPlayer.WalkingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).WalkingSpeed.Value * 1.3
					enemyPlayer.SprintingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).SprintingSpeed.Value * 1.3
					player.Character.Humanoid.WalkSpeed = player.SprintingSpeed.Value
					enemyHumanoid.WalkSpeed = enemyPlayer.SprintingSpeed.Value
					playHitSound()
					task.delay(3, function()
						player.WalkingSpeed.Value = killerFolder.WalkingSpeed.Value
						player.SprintingSpeed.Value = killerFolder.SprintingSpeed.Value
						enemyPlayer.WalkingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).WalkingSpeed.Value
						enemyPlayer.SprintingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).SprintingSpeed.Value
						player.Character.Humanoid.WalkSpeed = player.SprintingSpeed.Value
						enemyHumanoid.WalkSpeed = enemyPlayer.SprintingSpeed.Value
					end)

					-- if enemy player is blocking then speed the enemy and slow the killer, dont deal damage
				elseif enemyPlayer:GetAttribute("Resistance") then
					local damage = killerFolder.MouseOneDmg.Value * 0.5
					local willDie = (enemyHumanoid.Health - damage) <= 0

					if willDie then

						if player.Killer.Value == "Deerhunter" then
							SFoTH(player)
						end

						if skinFolder:FindFirstChild("ExecuteKiller") and skinFolder:FindFirstChild("ExecuteSurvivor") then
							local trackKiller = humanoid.Animator:LoadAnimation(skinFolder.ExecuteKiller)
							local trackSurvivor = enemyHumanoid.Animator:LoadAnimation(skinFolder.ExecuteSurvivor)
							task.delay(0, function()
								M1Debounce(player, true, trackKiller.Length / trackKiller.Speed)
							end)

							local targetPos = root.Position + root.CFrame.LookVector * 2
							enemyHRP.CFrame = CFrame.new(targetPos, root.Position)
							root.CFrame = CFrame.new(root.Position, enemyHRP.Position)

							enemyHRP.Anchored = true
							root.Anchored = true

							trackKiller:GetMarkerReachedSignal("Execute"):Once(function()
								enemyHumanoid.Health = 0
								playFinishSound()
								currentRoundTime += 20
							end)

							trackKiller:Play()
							trackSurvivor:Play()
							trackKiller.Ended:Wait()
							enemyHRP.Anchored = false
							root.Anchored = false
						else
							enemyHumanoid.Health = 0
						end

						-- if enemy player wont die and has resistance only take half damage
					else
						enemyHumanoid:TakeDamage(damage)
						playHitSound()

						enemyPlayer.SprintingSpeed.Value = player.SprintingSpeed.Value * 1.25
						enemyPlayer.WalkingSpeed.Value = player.WalkingSpeed.Value * 1.25
						enemyHumanoid.WalkSpeed = player.SprintingSpeed.Value

						task.delay(1.5, function()
							enemyPlayer.SprintingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).SprintingSpeed.Value
							enemyPlayer.WalkingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).WalkingSpeed.Value
							enemyHumanoid.WalkSpeed = enemyPlayer.SprintingSpeed.Value
						end)

						-- if enemy player will die and has resistance dont deal damage
					end
				elseif enemyPlayer:GetAttribute("Dodging") then
					enemyPlayer:SetAttribute("Dodging", nil)
					enemyPlayer.leaderstats.Score.Value += 10
					player.WalkingSpeed.Value = killerFolder.WalkingSpeed.Value * 0.9
					player.SprintingSpeed.Value = killerFolder.SprintingSpeed.Value * 0.9
					enemyPlayer.WalkingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).WalkingSpeed.Value * 1.2
					enemyPlayer.SprintingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).SprintingSpeed.Value * 1.2
					player.Character.Humanoid.WalkSpeed = player.SprintingSpeed.Value
					enemyHumanoid.WalkSpeed = enemyPlayer.SprintingSpeed.Value
					playHitSound()
					task.delay(3, function()
						player.WalkingSpeed.Value = killerFolder.WalkingSpeed.Value
						player.SprintingSpeed.Value = killerFolder.SprintingSpeed.Value
						enemyPlayer.WalkingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).WalkingSpeed.Value
						enemyPlayer.SprintingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).SprintingSpeed.Value
						player.Character.Humanoid.WalkSpeed = player.WalkingSpeed.Value
						enemyHumanoid.WalkSpeed = enemyPlayer.WalkingSpeed.Value
					end)

					-- if enemy player is dodging dont deal damage and slightly slow killer  + slightly speed enemy player
				else
					local damage = killerFolder.MouseOneDmg.Value
					local willDie = (enemyHumanoid.Health - damage) <= 0

					if willDie then

						if player.Killer.Value == "Deerhunter" then
							SFoTH(player)
						end

						local trackKiller = humanoid.Animator:LoadAnimation(skinFolder.ExecuteKiller)
						local trackSurvivor = enemyHumanoid.Animator:LoadAnimation(skinFolder.ExecuteSurvivor)
						task.delay(0, function()
							M1Debounce(player, true, trackKiller.Length / trackKiller.Speed)
						end)

						local targetPos = root.Position + root.CFrame.LookVector * 2
						enemyHRP.CFrame = CFrame.new(targetPos, root.Position)
						root.CFrame = CFrame.new(root.Position, enemyHRP.Position)

						enemyHRP.Anchored = true
						root.Anchored = true

						trackKiller:GetMarkerReachedSignal("Execute"):Once(function()
							enemyHumanoid.Health = 0
							playFinishSound()
							currentRoundTime += 20
						end)

						trackKiller:Play()
						trackSurvivor:Play()
						trackKiller.Ended:Wait()
						enemyHRP.Anchored = false
						root.Anchored = false

						-- if enemy player will die then finish off the enemy player
					else
						enemyHumanoid:TakeDamage(damage)
						playHitSound()

						enemyPlayer.SprintingSpeed.Value = player.SprintingSpeed.Value * 1.25
						enemyPlayer.WalkingSpeed.Value = player.WalkingSpeed.Value * 1.25
						enemyHumanoid.WalkSpeed = player.SprintingSpeed.Value

						task.delay(1.5, function()
							enemyPlayer.SprintingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).SprintingSpeed.Value
							enemyPlayer.WalkingSpeed.Value = ServerStorage.Characters:FindFirstChild(enemyPlayer.Survivor.Value).WalkingSpeed.Value
							enemyHumanoid.WalkSpeed = enemyPlayer.SprintingSpeed.Value
						end)

						-- if enemy player wont die then do m1 as normal
					end
				end
			end
			task.wait()
		end
	end)
end

local function AbilityDebounce(player, isFinisher, duration, bind)
	print(bind)
	-- print given bind for debugging
	if isFinisher then
		player:SetAttribute("Finisher", true)
		task.delay(duration, function()
			player:SetAttribute("Finisher", nil)
		end)
		
		-- if finisher then set finisher attribute and set it back to nil after duration
	else
		player:SetAttribute(bind, true)
		game.ReplicatedStorage.Core:FireClient(player, "Cooldown", bind, duration)
		task.delay(duration, function()
			player:SetAttribute(bind, nil)
		end)
		
		-- if not finisher then set attribute for bind and set it back to nil after duration
	end
end

local function HandleAbility(ability, player)
	print("func got")
	local abilityName = ability.Name
	print(abilityName)
	
	-- debugging stuff to check if the ability function is connected

	if player:GetAttribute("Finisher") then return end
	if player:GetAttribute(ability.Bind.Value) then return end
	
	-- if the player is on cooldown for that keybind or if the player is already doing a finisher then return

	print(ability.Bind.Value)

	for i,v in pairs(player.Character.Humanoid:GetPlayingAnimationTracks()) do
		v:Stop()
	end
	
	-- stop all animations to prevent animation stacking

	if abilityName == "Brace" then
		print("brace")
		print(game.ServerStorage.Characters.Lemoriel.Abilities.Brace.Cooldown.Value, ability.Bind.Value)
		AbilityDebounce(player, false, game.ServerStorage.Characters.Lemoriel.Abilities.Brace.Cooldown.Value, ability.Bind.Value)
		print("brace for impact lemoriel")
		-- debugging for brace ability + setting brace cooldown
		local track = player.Character.Humanoid.Animator:LoadAnimation(game.ServerStorage.Characters.Lemoriel:FindFirstChild(player.SurvivorSkin.Value).BlockAnim)
		track:Play()
		-- start brace animation
		local sfx = game.ServerStorage.Characters.Lemoriel:FindFirstChild(player.SurvivorSkin.Value).Block:Clone()
		sfx.Parent = player.Character.HumanoidRootPart
		sfx:Play()
		Debris:AddItem(sfx, sfx.TimeLength)
		-- start brace sound
		player.WalkingSpeed.Value = 5
		player.SprintingSpeed.Value = 5
		player.Character.Humanoid.WalkSpeed = 5
		-- slow player down
		player:SetAttribute("Blocking", true)
		-- set blocking state
		task.wait(1)
		if player:GetAttribute("Blocking") then
			player:SetAttribute("Blocking", nil)
			player.WalkingSpeed.Value = 9
			player.SprintingSpeed.Value = 24
			player.Character.Humanoid.WalkSpeed = 24
		end
		-- if player is still blocking after block duration (1 second) then stop blocking
		track:Stop()
		
		-- stop brace animation
	elseif abilityName == "Trace" then
		print("trace")
		print(game.ServerStorage.Characters.Lemoriel.Abilities.Trace.Cooldown.Value, ability.Bind.Value)
		AbilityDebounce(player, false, game.ServerStorage.Characters.Lemoriel.Abilities.Trace.Cooldown.Value, ability.Bind.Value)
		print("lemoriel has eyes everywhere...")
		-- debugging for trace + setting trace cd
		local track = player.Character.Humanoid.Animator:LoadAnimation(game.ServerStorage.Characters.Lemoriel:FindFirstChild(player.SurvivorSkin.Value).TrackAnim)
		track:Play()
		-- trace anim
		local sfx = game.ServerStorage.Characters.Lemoriel:FindFirstChild(player.SurvivorSkin.Value).Track:Clone()
		sfx.Parent = player.Character.HumanoidRootPart
		sfx:Play()
		Debris:AddItem(sfx, sfx.TimeLength)
		-- trace sfx
		player.WalkingSpeed.Value = 5
		player.SprintingSpeed.Value = 5
		player.Character.Humanoid.WalkSpeed = 5
		-- slow player
		task.wait(1)
		game.ReplicatedStorage.Core:FireClient(player, "Highlight", Color3.new(0.561608, 0.0153811, 1), Color3.new(0.906355, 0.0145418, 1))
		-- fire client to highlight killer (ends on its own on the client)
		task.wait(1)
		player.WalkingSpeed.Value = 9
		player.SprintingSpeed.Value = 24
		player.Character.Humanoid.WalkSpeed = 24
		-- reset player speed
		track:Stop()
		-- stop anim
	elseif abilityName == "Patch" then
		print("patch")
		print(game.ServerStorage.Characters.Lemoriel.Abilities.Patch.Cooldown.Value, ability.Bind.Value)
		AbilityDebounce(player, false, game.ServerStorage.Characters.Lemoriel.Abilities.Patch.Cooldown.Value, ability.Bind.Value)
		print("lemoriel has eyes everywhere...")
		-- debugging + set cd for patch
		local track = player.Character.Humanoid.Animator:LoadAnimation(game.ServerStorage.Characters.Lemoriel:FindFirstChild(player.SurvivorSkin.Value).PatchAnim)
		track:Play()
		-- play patch anim
		player.WalkingSpeed.Value = 5
		player.SprintingSpeed.Value = 5
		player.Character.Humanoid.WalkSpeed = 5
		-- set walkspeed
		task.wait(1.5)
		player.Character.Humanoid.Health += ability.Heal.Value
		-- after wait add health to player
		local sfx = game.ServerStorage.Characters.Lemoriel:FindFirstChild(player.SurvivorSkin.Value).Patch:Clone()
		sfx.Parent = player.Character.HumanoidRootPart
		sfx:Play()
		Debris:AddItem(sfx, sfx.TimeLength)
		-- player health sfx
		task.wait(1)
		player.WalkingSpeed.Value = 9
		player.SprintingSpeed.Value = 24
		player.Character.Humanoid.WalkSpeed = 24
		-- reset player speed after a second
		track:Stop()
		-- stop anim
	elseif abilityName == "Cyber Rush" then
		print("cameron is fast")
		local dashSpeed = 120
		local dashDuration = 1
		local damage = game.ServerStorage.Characters.Camcam.Abilities["Cyber Rush"].Damage.Value
		local targetRagdollTime = 1
		local selfRagdollTime = 2
		AbilityDebounce(player, false, game.ServerStorage.Characters.Camcam.Abilities["Cyber Rush"].Cooldown.Value, ability.Bind.Value)
		
		-- debug, variables set, and cd set for CR

		local function ragdollCharacter(char, duration)
			if not char then return end
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			local root = char:FindFirstChild("HumanoidRootPart")
			if not humanoid or not root then return end

			for _, v in ipairs(root:GetChildren()) do
				if v:IsA("BodyVelocity") or v:IsA("BodyGyro") then
					v:Destroy()
				end
			end

			humanoid.PlatformStand = true
			humanoid:ChangeState(Enum.HumanoidStateType.Physics)

			task.delay(duration, function()
				if humanoid then
					humanoid.PlatformStand = false
					humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end)
		end
		
		-- ragdoll code for when you get hit by CR or hit something when using CR

		local function dashAttack(player)
			print("dash function was here")
			local char = player.Character
			if not char then return end
			print("did it return end 1")
			local root = char:FindFirstChild("HumanoidRootPart")
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if not root or not humanoid then return end
			print("did it return end 2")
			if player:GetAttribute("isDashing") then return end
			print("did it return end 3")
			player:SetAttribute("isDashing", true)
			
			-- if not char, root, humanoid, or if the player is already dashing then return + debugging

			local animation = game.ServerStorage.Characters.Camcam:FindFirstChild(player.KillerSkin.Value).DashAnim
			local track = humanoid:WaitForChild("Animator"):LoadAnimation(animation)
			track:Play()
			
			-- play CR anim

			local dashSfx = game.ServerStorage.Characters.Camcam:FindFirstChild(player.KillerSkin.Value).Dash:Clone()
			dashSfx.Parent = root
			dashSfx:Play()
			game.Debris:AddItem(dashSfx, dashSfx.TimeLength)
			
			-- play CR sound

			local bodyVel = Instance.new("BodyVelocity")
			bodyVel.MaxForce = Vector3.new(math.huge, 0, math.huge)
			bodyVel.Velocity = root.CFrame.LookVector * dashSpeed
			bodyVel.Parent = root
			
			-- add bodyvelocity for dashing

			local gyro = Instance.new("BodyGyro")
			gyro.MaxTorque = Vector3.new(1e5,1e5,1e5)
			gyro.P = 5000
			gyro.CFrame = root.CFrame
			gyro.Parent = root
			
			-- add bodygryo for dashing

			local dashActive = true
			local alreadyHit = {}
			
			-- dashactive variable + hit table

			local function endDash()
				print("Noooo dont stop")
				if not dashActive then return end
				dashActive = false
				bodyVel:Destroy()
				gyro:Destroy()
				if track.IsPlaying then track:Stop() end
				player:SetAttribute("isDashing", nil)
				-- code to end the dash, stop the animation, and destroy the bodyvelocity and bodygyro, also disable attribute
			end

			local connection
			connection = root.Touched:Connect(function(part)
				-- ontouched connection
				if not dashActive then return end
				if char:IsAncestorOf(part) then return end

				if game.CollectionService:HasTag(part, "DashAllowed") then
					return
				end

				local enemyChar = part:FindFirstAncestorOfClass("Model")
				local enemyHumanoid = enemyChar and enemyChar:FindFirstChildOfClass("Humanoid")

				if enemyHumanoid and enemyChar ~= char and not alreadyHit[enemyChar] then
					alreadyHit[enemyChar] = true
					enemyHumanoid:TakeDamage(damage)
					showStatusEffect("Ragdolled", 1, enemyChar, 1)
					showStatusEffect("Ragdolled", 1, player, 2)
					ragdollCharacter(enemyChar, targetRagdollTime)
					ragdollCharacter(char, selfRagdollTime)

					player.leaderstats.Score.Value += 20
				elseif not enemyHumanoid then
					endDash()
					root.Anchored = true
					root.Velocity = Vector3.new(0, 0, 0)
					ragdollCharacter(char, 0.5)
					task.wait(0.25)
					root.Anchored = false
				end
			end)

			task.delay(dashDuration, function()
				-- after duration is done end the dahs
				print("Ew delay")
				endDash()
				if connection then connection:Disconnect() end
			end)
		end

		dashAttack(player)
	elseif abilityName == "Overclocked Slam" then
		local char = player.Character
		if not char or not char:FindFirstChild("HumanoidRootPart") then return end

		local humanoidRoot = char.HumanoidRootPart
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end

		local damage = game.ServerStorage.Characters.Camcam.Abilities["Overclocked Slam"].Damage.Value
		AbilityDebounce(player, false, game.ServerStorage.Characters.Camcam.Abilities["Overclocked Slam"].Cooldown.Value, ability.Bind.Value)
		
		-- if not char, root, or humanoid return end, set damage and set cooldown for OS

		humanoidRoot.Anchored = true
		
		-- prevents movement

		local animation = game.ServerStorage.Characters.Camcam:FindFirstChild(player.KillerSkin.Value).SlamAnim
		local animTrack = humanoid:WaitForChild("Animator"):LoadAnimation(animation)
		animTrack:Play()
		
		-- play animation

		task.wait(0.7)
		
		-- wait a windup

		local slamHitbox = Instance.new("Part")
		slamHitbox.Name = "SlamHitbox"
		slamHitbox.Size = Vector3.new(15, 5, 15)
		slamHitbox.Color = Color3.new(1, 0, 0)
		slamHitbox.Transparency = 0.5
		slamHitbox.CanCollide = false
		slamHitbox.Anchored = false
		slamHitbox.Massless = true
		slamHitbox.CFrame = humanoidRoot.CFrame
		slamHitbox.Parent = workspace

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = humanoidRoot
		weld.Part1 = slamHitbox
		weld.Parent = slamHitbox
		
		-- create and weld a hitbox

		local SFX = game.ServerStorage.Characters.Camcam:FindFirstChild(player.KillerSkin.Value).Slam:Clone()
		SFX.Parent = humanoidRoot
		SFX:Play()
		game.Debris:AddItem(SFX, SFX.TimeLength)
		
		-- play OS sfx

		local newVFX = game.ReplicatedStorage.VFX.Characters.Camcam.Slam:Clone()
		newVFX.Parent = char.HumanoidRootPart
		newVFX.Position = newVFX.Position - Vector3.new(0, 2, 0)
		
		-- add slam vfx

		local hitTargets = {}
		local connection
		
		-- create connection and hit table for OS

		connection = slamHitbox.Touched:Connect(function(part)
			-- ontouched connection for OS
			local enemyChar = part:FindFirstAncestorOfClass("Model")
			local enemyHumanoid = enemyChar and enemyChar:FindFirstChildOfClass("Humanoid")

			if enemyHumanoid and enemyChar ~= char and not hitTargets[enemyChar] then
				hitTargets[enemyChar] = true
				enemyHumanoid:TakeDamage(damage)

				player.leaderstats.Score.Value += 10

				for i, v in pairs(players:GetPlayers()) do
					if v.Team == game.Teams.COMPETITOR and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
						local distance = (v.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
						if distance <= 30 then
							game.ReplicatedStorage.Core:FireClient(player, "Highlight2", Color3.new(0.332296, 0.865064, 1), Color3.new(0.140963, 0.543481, 1))
						end
					end
				end

				if player:GetAttribute("Enraged") ~= true then
					player:SetAttribute("Damage", player:GetAttribute("Damage") + damage)
					player:SetAttribute("Abilities", player:GetAttribute("Abilities") + 1)
				end
			end
		end)

		task.wait(.15)
		
		-- wait a bit

		if connection then connection:Disconnect() end
		if slamHitbox then slamHitbox:Destroy() end
		
		-- destroy hitbox and connections

		task.wait(0.2)
		if animTrack.IsPlaying then animTrack:Stop() end
		
		-- stop anim
		
		task.wait(0.5)
		humanoidRoot.Anchored = false
		
		-- wait and allow movement
		if newVFX then newVFX:Destroy() end
		-- destroy vfx
	elseif abilityName == "Snack Rage" then
		local char = player.Character
		if not char or not char:FindFirstChild("HumanoidRootPart") then return end

		local humanoidRoot = char.HumanoidRootPart
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end
		AbilityDebounce(player, false, game.ServerStorage.Characters.Camcam.Abilities["Snack Rage"].Cooldown.Value, ability.Bind.Value)
		
		-- if not char, root, or humanoid return end, set SR cd

		humanoidRoot.Anchored = true
		
		-- dont allow movement

		local animation = game.ServerStorage.Characters.Camcam:FindFirstChild(player.KillerSkin.Value).SnackRage
		local animTrack = humanoid:WaitForChild("Animator"):LoadAnimation(animation)
		animTrack:Play()
		
		-- play anim

		task.wait(0.5)

		local chips = char:FindFirstChild("Chips")
		if chips then
			chips.Transparency = 0
		end
		
		-- show chips after a wait

		task.wait(1.3)

		local SFX = game.ServerStorage.Characters.Camcam:FindFirstChild(player.KillerSkin.Value).Eat:Clone()
		SFX.Parent = humanoidRoot
		SFX:Play()
		game.Debris:AddItem(SFX, SFX.TimeLength)
		
		-- play sfx after a wait

		task.wait(1)

		humanoidRoot.Anchored = false
		
		-- allow movement

		game.ReplicatedStorage.Highlight:FireClient(player, Color3.new(1,0,0), true)
		
		-- show highlight on survivors

		if chips then
			chips.Transparency = 1
		end
		
		-- hide chips

		player:SetAttribute("Enraged", true)
		
		-- set enraged state

		local baseTime = 15
		local addedTime = 10
		local maxTime = 45

		local currentTime = baseTime
		
		-- enraged time variables

		player.WalkingSpeed.Value += 5
		player.SprintingSpeed.Value += 5
		
		-- addwalkspeed

		local origM1 = game.ServerStorage.Characters.Camcam.MouseOneDmg.Value
		local origQ = game.ServerStorage.Characters.Camcam.AbilityOneDmg.Value
		local origE = game.ServerStorage.Characters.Camcam.AbilityTwoDmg.Value
		
		-- set original damage values

		game.ServerStorage.Characters.Camcam.MouseOneDmg.Value = game.ServerStorage.Characters.Camcam.MouseOneDmg.Value + (game.ServerStorage.Characters.Camcam.MouseOneDmg.Value * 20 / 100)
		game.ServerStorage.Characters.Camcam.AbilityOneDmg.Value = game.ServerStorage.Characters.Camcam.AbilityOneDmg.Value + (game.ServerStorage.Characters.Camcam.AbilityOneDmg.Value * 20 / 100)
		game.ServerStorage.Characters.Camcam.AbilityTwoDmg.Value = game.ServerStorage.Characters.Camcam.AbilityTwoDmg.Value + (game.ServerStorage.Characters.Camcam.AbilityTwoDmg.Value * 20 / 100)
		
		-- set new damage

		game.ReplicatedStorage.Died.OnServerEvent:Connect(function(rage)
			if rage == true then
				if currentTime + addedTime >= 45 then
					print("maximum time, ending rage")
					currentTime = 1
				else
					currentTime += addedTime
				end
			end
		end)
		
		-- check when died and add time unless max time

		while currentTime > 0 do
			task.wait(1)
			currentTime -= 1
		end
		
		-- loop for enraged state

		player.WalkingSpeed.Value -= 5
		player.SprintingSpeed.Value -= 5
		game.ServerStorage.Characters.Camcam.MouseOneDmg.Value = origM1
		game.ServerStorage.Characters.Camcam.AbilityOneDmg.Value = origQ
		game.ServerStorage.Characters.Camcam.AbilityTwoDmg.Value = origE
		player:SetAttribute("Enraged", nil)
		
		-- reset walkspeed values and damage, also remove enraged state

		char.Humanoid.WalkSpeed = player.WalkingSpeed.Value
		
		-- reset humanoid walkspeed

		game.ReplicatedStorage.Highlight:FireClient(player, Color3.new(1, 0, 0), false)
		
		-- reset highlights
	end
end