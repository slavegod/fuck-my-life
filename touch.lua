--!strict
--!optimize 2

local task_wait = task.wait
local task_spawn = task.spawn

local function get_root(part: BasePart): BasePart
    local current = part.Parent
    while current do
        if current:IsA("Model") then
            return current:FindFirstChild("HumanoidRootPart") or current.PrimaryPart or part
        end
        current = current.Parent
    end
    return part
end

local function fire_touch_interest(part: BasePart, target: BasePart, mode: number): boolean
    if not part or not part:IsA("BasePart") or not target or not target:IsA("BasePart") then
        return false
    end
    
    local original_cf = part.CFrame
    local original_collide = part.CanCollide
    local original_vel = part.AssemblyLinearVelocity
    local original_avel = part.AssemblyAngularVelocity
    
    part.CanCollide = false
    
    local success = pcall(function()
        if mode == 0 then
            part.CFrame = target.CFrame
            task_wait()
            part.CFrame = target.CFrame * CFrame.new(0, 0.01, 0)
            task_wait()
            part.CFrame = target.CFrame
            task_wait()
        else
            local offset = target.Size.Y + part.Size.Y + 10
            part.CFrame = target.CFrame * CFrame.new(0, offset, 0)
            task_wait()
        end
    end)
    
    task_spawn(function()
        task_wait(0.1)
        if part and part.Parent then
            part.CFrame = original_cf
            part.CanCollide = original_collide
            part.AssemblyLinearVelocity = original_vel
            part.AssemblyAngularVelocity = original_avel
        end
    end)
    
    return success
end

local function fire_touch_enhanced(part: BasePart | Model, target: BasePart, mode: number): boolean
    local actual_part = part
    
    if part:IsA("Model") then
        local hrp = part:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            actual_part = hrp
        else
            actual_part = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart")
        end
    end
    
    if not actual_part then
        return false
    end
    
    local character = actual_part.Parent
    if character and character:IsA("Model") and character:FindFirstChild("Humanoid") then
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            actual_part = hrp
        end
    end
    
    return fire_touch_interest(actual_part, target, mode)
end
