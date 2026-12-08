local vanilla, retail

local function Secret(v)
	if v == nil or not issecretvalue then return false end
	local ok, s = pcall(issecretvalue, v)
	return ok and s == true
end

local function Call(f, ...)
	if not f then return nil end
	local ok, r = pcall(f, ...)
	if not ok or Secret(r) then return nil end
	return r
end

local function Truthy(v)
	if Secret(v) then return false end
	return v and true or false
end

local function Relaxed()
	local E = Enum and Enum.LFGEntryGeneralPlaystyle
	return E and E.FunRelaxed, E and E.None
end

local function Refresh(view)
	local d = view.PlayStyleDropdown
	if d and d.GenerateMenu then Call(d.GenerateMenu, d) end
end

local function PickVanilla(view)
	if type(view) ~= "table" or not view.PlayStyleDropdown then return end
	local relaxed, none = Relaxed()
	if not relaxed or not LFGListingActivityView_OnPlayStyleSelectedInternal then return end
	if view.generalPlaystyle ~= nil and view.generalPlaystyle ~= none then return end
	if C_LFGList and C_LFGList.HasActiveEntryInfo and Truthy(Call(C_LFGList.HasActiveEntryInfo)) then return end
	Call(LFGListingActivityView_OnPlayStyleSelectedInternal, view, relaxed)
	Refresh(view)
end

local function PickRetail(self)
	if type(self) ~= "table" then return end
	local relaxed, none = Relaxed()
	if not relaxed or not LFGListEntryCreation_OnPlayStyleSelectedInternal then return end
	if LFGListEntryCreation_IsEditMode and Truthy(Call(LFGListEntryCreation_IsEditMode, self)) then return end
	if self.generalPlaystyle ~= nil and self.generalPlaystyle ~= none then return end
	Call(LFGListEntryCreation_OnPlayStyleSelectedInternal, self, relaxed)
	Refresh(self)
end

local function Later(f, s) C_Timer.After(0, function() f(s) end) end

local function Hook()
	local view = LFGListingFrame and LFGListingFrame.ActivityView
	if not vanilla and view then
		vanilla = true
		view:HookScript("OnShow", function(s) PickVanilla(s) Later(PickVanilla, s) end)
		if view:IsShown() then PickVanilla(view) end
	end
	local ec = LFGListFrame and LFGListFrame.EntryCreation
	if not retail and ec and LFGListEntryCreation_Show then
		retail = true
		hooksecurefunc("LFGListEntryCreation_Show", PickRetail)
		ec:HookScript("OnShow", function(s) Later(PickRetail, s) end)
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE")
f:SetScript("OnEvent", function(_, event)
	if event == "LFG_LIST_ACTIVE_ENTRY_UPDATE" then
		local view = LFGListingFrame and LFGListingFrame.ActivityView
		if view and view:IsVisible() then Later(PickVanilla, view) end
	else
		Hook()
	end
end)
Hook()
