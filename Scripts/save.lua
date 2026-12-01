local Save = {}

function Save:Reset()
    self.ap_notebook = nil
    self.received_items = 0
    self.sold_garbage_bags = 0
    self.checked_location_names = {}
    self.skip_claimed = {}
    self.pending_fuse_blowouts = 0
    self.daily_tasks_done = 0
    self.sold_signals = {0, 0, 0, 0}
    self.servers_repaired = 0
    self.transformers_repaired = 0
    self.fuses_replaced = 0
end
Save:Reset()

function Save:GetAPNotebook()
    if self.ap_notebook == nil then
        self.ap_notebook = self:FindAPNotebook()
        if self.ap_notebook then return self.ap_notebook end
        print("Creating new AP notebook")

        local out = {}
        GetGameMode():spawnPropThroughGamemode(
            FName("clipboard"),
            -- On the black cube underneath Alpha Base
            { ["Translation"] = { X = -415, Y = -1560, Z = -3346 }, ["Scale3D"] = { ["X"] = 1.0, ["Y"] = 1.0, ["Z"] = 1.0 } },
            1,
            out
        )
        self.ap_notebook = out["actor "]
        self.ap_notebook.Key = FName("__AP_NOTEBOOK__")
        self:SaveDataToNotebook()
        self.ap_notebook:upd()
    elseif not self.ap_notebook:IsValid() then
        return nil  -- We had a notebook but we lost it: wait for it
    end
    return self.ap_notebook
end

function Save:FindAPNotebook()
    local notebooks = FindAllOf("prop_notebook_C") or {}
    for _, notebook in ipairs(notebooks) do
        if notebook.Key:ToString() == "__AP_NOTEBOOK__" then
            print("Found AP notebook")
            return notebook
        end
    end
    return nil
end

function Save:LoadNotebookData()
    local ap_notebook = self:FindAPNotebook()
    if ap_notebook and ap_notebook:IsValid() then
        local tokens = {}
        local text = ap_notebook.Text[1]:ToString() or ""
        for token in string.gmatch(text, "[^,]*") do
            table.insert(tokens, token)
        end
        if #tokens >= 3 and #tokens[1] > 0 and #tokens[2] > 0 then
            Server = tokens[1]
            Slot = tokens[2]
            Password = tokens[3]
        end

        self.received_items = tonumber(ap_notebook.Text[2]:ToString()) or 0
        self.sold_garbage_bags = tonumber(ap_notebook.Text[3]:ToString()) or 0
        self.checked_location_names = {}
        for name in string.gmatch(ap_notebook.Text[4]:ToString() or "", "[^,]+") do
            table.insert(self.checked_location_names, name)
        end
        self.skip_claimed = {}
        for name in string.gmatch(ap_notebook.Text[5]:ToString() or "", "[^,]+") do
            table.insert(self.skip_claimed, name)
        end
        self.pending_fuse_blowouts = tonumber(ap_notebook.Text[6]:ToString()) or 0
        self.daily_tasks_done = tonumber(ap_notebook.Text[7]:ToString()) or 0
        self.sold_signals = {}
        for val in string.gmatch(ap_notebook.Text[8]:ToString() or "", "[^,]+") do
            table.insert(self.sold_signals, tonumber(val))
        end
        self.servers_repaired = tonumber(ap_notebook.Text[9]:ToString()) or 0
        self.transformers_repaired = tonumber(ap_notebook.Text[10]:ToString()) or 0
        self.fuses_replaced = tonumber(ap_notebook.Text[11]:ToString()) or 0
    end
end

function Save:SaveDataToNotebook(attempt)
    if not AP then
        print("Preventing save while disconnected")
        return
    end
    if attempt and attempt >= 3 then
        AddHint("AP save failed in 3 tries", HintType.Error)
        return
    end
    local ap_notebook = self:GetAPNotebook()
    if ap_notebook and ap_notebook:IsValid() then
        ap_notebook.Text[1] = FString(Server .. "," .. Slot .. "," .. Password)
        ap_notebook.Text[2] = FString(tostring(self.received_items))
        ap_notebook.Text[3] = FString(tostring(self.sold_garbage_bags))
        ap_notebook.Text[4] = FString(table.concat(self.checked_location_names, ","))
        ap_notebook.Text[5] = FString(table.concat(self.skip_claimed, ","))
        ap_notebook.Text[6] = FString(tostring(self.pending_fuse_blowouts))
        ap_notebook.Text[7] = FString(tostring(self.daily_tasks_done))
        ap_notebook.Text[8] = FString(table.concat(self.sold_signals, ","))
        ap_notebook.Text[9] = FString(tostring(self.servers_repaired))
        ap_notebook.Text[10] = FString(tostring(self.transformers_repaired))
        ap_notebook.Text[11] = FString(tostring(self.fuses_replaced))
        ap_notebook:upd()
    else
        AddHint("AP save failed. Retrying", HintType.Warning)
        ExecuteWithDelay(1000, function() self:SaveDataToNotebook((attempt or 0) + 1) end)
    end
end

function Save:GetRecievedItems()
    return self.received_items
end

function Save:SetRecievedItems(val)
    self.received_items = val
    print("SAVE RECEIVED ITEMS IS NOW " .. tostring(self.received_items))
    self:SaveDataToNotebook()
    return true
end

function Save:GetSoldGarbageBags()
    return self.sold_garbage_bags
end

function Save:SetSoldGarbageBags(val)
    self.sold_garbage_bags = val
    print("SAVE SOLD TRASH BAGS IS NOW " .. tostring(self.sold_garbage_bags))
    self:SaveDataToNotebook()
    return true
end

function Save:GetCheckedLocationNames()
    return self.checked_location_names
end

function Save:AddCheckedLocationName(val)
    table.insert(self.checked_location_names, val)
    print("SAVE CHECKED LOCATIONS IS NOW " .. table.concat(self.checked_location_names, ","))
    self:SaveDataToNotebook()
    return true
end

function Save:WasSkipClaimed(val)
    return array_contains(self.skip_claimed, val)
end

function Save:AddSkipClaimedItem(val)
    table.insert(self.skip_claimed, val)
    print("SAVE AUTO CLAIMED IS NOW " .. table.concat(self.skip_claimed, ","))
    self:SaveDataToNotebook()
    return true
end

function Save:ShiftSkipClaimed()
    table.remove(self.skip_claimed, 1)
    print("SAVE AUTO CLAIMED IS NOW " .. table.concat(self.skip_claimed, ","))
    self:SaveDataToNotebook()
    return true
end

function Save:GetPendingFuseBlowouts()
    return self.pending_fuse_blowouts
end

function Save:SetPendingFuseBlowouts(val)
    self.pending_fuse_blowouts = val
    print("SAVE PENDING BLOWOUTS IS NOW " .. tostring(self.pending_fuse_blowouts))
    self:SaveDataToNotebook()
    return true
end

function Save:GetDailyTasksDone()
    return self.daily_tasks_done
end

function Save:SetDailyTasksDone(val)
    self.daily_tasks_done = val
    print("SAVE DAILY TASKS DONE IS NOW " .. tostring(self.daily_tasks_done))
    self:SaveDataToNotebook()
    return true
end

function Save:GetSoldSignals(level)
    return self.sold_signals[level + 1]
end

function Save:SetSoldSignals(level, val)
    self.sold_signals[level + 1] = val
    print("SAVE SOLD SIGNALS DONE IS NOW " .. table.concat(self.sold_signals, ","))
    self:SaveDataToNotebook()
    return true
end

function Save:GetAllSoldSignals()
    return self.sold_signals
end

function Save:SetAllSoldSignals(val)
    self.sold_signals = val
    print("SAVE SOLD SIGNALS DONE IS NOW " .. table.concat(self.sold_signals, ","))
    self:SaveDataToNotebook()
    return true
end

function Save:GetServersRepaired()
    return self.servers_repaired
end

function Save:SetServersRepaired(val)
    self.servers_repaired = val
    print("SAVE SERVERS REPAIRED DONE IS NOW " .. tostring(self.servers_repaired))
    self:SaveDataToNotebook()
    return true
end

function Save:GetTransformersRepaired()
    return self.transformers_repaired
end

function Save:SetTransformersRepaired(val)
    self.transformers_repaired = val
    print("SAVE TRANSFORMERS REPAIRED DONE IS NOW " .. tostring(self.transformers_repaired))
    self:SaveDataToNotebook()
    return true
end

function Save:GetFusesReplaced()
    return self.fuses_replaced
end

function Save:SetFusesReplaced(val)
    self.fuses_replaced = val
    print("SAVE FUSES REPLACED DONE IS NOW " .. tostring(self.fuses_replaced))
    self:SaveDataToNotebook()
    return true
end

return Save
