--[[ PhoneController
    @author @Daystopia
    @version 1.0.7
    @date 2025-08-19
]]
local PhoneController = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--[[ Utility ]]
local Utility = {
	Controller = require(ReplicatedStorage.Modules.Utility.Controller),
	Sound = require(ReplicatedStorage.Modules.Utility.Sound),
	Preset = require(ReplicatedStorage.Modules.Utility.Preset),
	Camera = require(ReplicatedStorage.Modules.Utility.Camera)
}

--[[ Dependencies ]]
PhoneController.Dependencies = {
	"Event",
	"Pose"
}

--[[ Modules ]]
PhoneController.Modules = {
	"Phone",
	"Market",
	"Object",
	"Animation"
}

--[[ Constants ]]
local PHONE_APPS = {
	home = "homeContainer",
	housing = "propertiesContainer",
	avatar = "avatarContainer",
	vehicles = "vehicleContainer",
	items = "itemsContainer",
	weather = "weatherContainer",
	shop = "shopContainer",
	settings = "settingsContainer",
	emotes = "emotesContainer",
	profile = "profileContainer",
	phone = "callsListContainer",
	message = "messagesContainer",
	message_thread = "messageThreadContainer",
	contacts = "contactsListContainer",
	contact_details = "contactsContainer",
	calls = "callsListContainer",
	receive_call = "receiveCallContainer",
	notifications = "notificationsContainer",
	roleplay = "roleplayContainer",
	wallpaper = "wallpaperContainer",
	houseSelection = "houseSelectionContainer",
	houseControls = "houseControlsContainer",
	roommates = "roommatesContainer",
	carColor = "carColorContainer"
}

local NO_ANIMATION = {
	notifications = true,
	wallpaper = true,
	message_thread = true,
	contact_details = true
}

local PURCHASE_COLORS = {
	PURCHASE = Color3.fromRGB(137, 221, 109),
	EQUIP = Color3.fromRGB(100, 150, 255),
	UNEQUIP = Color3.fromRGB(255, 100, 100)
}

local ROLE_COLORS = {
	Freshmen = { Color = Color3.fromRGB(13, 105, 172), Stroke = Color3.fromRGB(0, 32, 96) },
	Sophomore = { Color = Color3.fromRGB(99, 95, 98), Stroke = Color3.fromRGB(64, 64, 64) },
	Junior = { Color = Color3.fromRGB(255, 163, 0), Stroke = Color3.fromRGB(255, 89, 0) },
	Senior = { Color = Color3.fromRGB(0, 162, 255), Stroke = Color3.fromRGB(0, 32, 96) },
	Teacher = { Color = Color3.fromRGB(0, 255, 0), Stroke = Color3.fromRGB(0, 128, 0) },
	Athlete = { Color = Color3.fromRGB(255, 0, 0), Stroke = Color3.fromRGB(128, 0, 0) },
	Coach = { Color = Color3.fromRGB(255, 191, 128), Stroke = Color3.fromRGB(255, 89, 0) },
	Counselor = { Color = Color3.fromRGB(0, 0, 255), Stroke = Color3.fromRGB(0, 32, 96) },
	Janitor = { Color = Color3.fromRGB(0, 255, 0), Stroke = Color3.fromRGB(0, 128, 0) },
	Cheerleader = { Color = Color3.fromRGB(255, 0, 191), Stroke = Color3.fromRGB(255, 0, 0) },
	Principal = { Color = Color3.fromRGB(128, 0, 0), Stroke = Color3.fromRGB(127, 89, 59) },
	Security = { Color = Color3.fromRGB(0, 0, 0), Stroke = Color3.fromRGB(0, 0, 0) },
	["Popular Kid"] = { Color = Color3.fromRGB(255, 163, 0), Stroke = Color3.fromRGB(255, 89, 0) },
	Nurse = { Color = Color3.fromRGB(128, 0, 255), Stroke = Color3.fromRGB(75, 0, 130) }
}

local NAME_MAX = 20
local BIO_MAX = 50
local MESSAGE_LIMIT_ENABLED = false
local MESSAGE_LIMIT_LENGTH = 50
local MESSAGE_UNLIMITED_LENGTH = 1000
local HOTBAR_SLOT_LIMIT = 10

local AVATAR_LIMITS = {
	hat = 7,
	hair = 8,
	face = 1,
	faceAccessory = 7,
	pants = 1,
	shirt = 1,
	shoes = 1,
	shoulder = 4,
	neck = 1,
	front = 1,
	back = 1,
	waist = 2
}

local WALLPAPER_IMAGES = {
	pink = "75788891025045"
}

local APP_ICONS = {
	settings = "92171362503400",
	housing = "92291667775088",
	items = "139757402630937",
	phone = "79003577686457",
	messages = "129918037979421",
	contact = "85098529358008",
	weather = "121669966778266",
	shop = "108462377765583",
	profile = "81378010617956",
	emotes = "111201247227098",
	avatar = "109883891913490",
	vehicles = "110978035479228"
}

--[[ State ]]
local Controllers
local Modules
local State = {
	ui = {
		gui = nil,
		containers = {
			phone = nil,
			home = nil,
			weather = nil,
			profile = nil,
			calls = nil,
			contacts = nil,
			contact_details = nil,
			call = nil,
			receive_call = nil,
			messages = nil,
			message_thread = nil,
			vehicles = nil,
			emotes = nil
		},
		original_positions = {}
	},
	phone = {
		is_open = false,
		current_app = "home",
		previous_app = "home",
		open_apps = {},
		transitioning = false,
		is_locked = true,
		items_setup = false,
		dropdown_connections = {},
		roommate_dropdown_connections = {},
		call_connections = {},
		sort_items = nil,
		settings = {},
		app_debounce = 0,
		call_debounce = 0,
		incoming_call_debounce = 0,
		active_tweens = {},
		ringing_connection = nil,
		ringtone_sound = nil,
		app_opening = false,
		sort_vehicles = nil,
		vehicles_setup = false,
		vehicle_dropdown_connections = nil,
		sort_emotes = nil,
		emotes_setup = false,
		emote_dropdown_connections = nil,
		use_catalog_emotes = false,
		emote_search_debounce = 0,
		emote_buttons_cache = {},
		emote_viewport_cache = {},
		emotes_loaded = false,
		emotes_loaded_avatar = false,
		emotes_data = {},
		resize_connections = {}
	},
	avatar = {
		currentPage = 1,
		currentSearch = "",
		currentTab = "clothing",
		currentSubTab = "all",
		hitLastPage = false,
		scrollDebounce = false,
		scrollConnection = nil,
		equippedItems = {},
		catalogResults = {},
		characterRotation = 0,
		cameraDistance = 12,
		cameraConnections = {},
		headerDebounce = 0,
		subHeaderDebounce = 0,
		itemSelectionDebounce = 0
	},
	data = {
		apps = {},
		settings = {},
		profile = {},
		notifications = {}
	},
	notifications = {
		queue = {},
		showing = false,
		notification = nil,
		lastNotification = nil,
		lastNotificationTime = 0,
		lastSlideNotification = nil,
		lastSlideNotificationTime = 0
	},
	time = {
		label = nil,
		connection = nil,
		original_position = nil
	},
	weather = {
		data = nil,
		icons = {
			locked = nil,
			weather = nil
		}
	},
	calls = {
		active = {
			user_id = nil,
			display_name = nil
		},
		timer = {
			start_time = nil,
			connection = nil
		}
	},
	messages = {
		threads = {},
		current = {
			user_id = nil,
			thread_id = nil
		}
	},
	contacts = {
		current = {
			user_id = nil,
			display_name = nil
		}
	},
	pending = {
		deep_link_user_id = nil,
		deep_link_name = nil
	},
	housing = {
		owns_property = false,
		property_type = nil,
		current_plot = nil,
		party_cooldown = 0,
		permissions = {},
		available_plots = {},
		current_plot_index = 1,
		camera_debounce = 0,
		door_locked = false
	},
	hotbar = {
		slots = {},
		equipped = {}
	},
	limitNotificationShowing = false,
	shop = {
		populated = false,
		animating = false,
		button = nil
	}
}

local APP_ACTIONS = {
	weather = function(self)
		self:RequestWeather()
		self:UpdateWeather(State.ui.containers.weather)
	end,
	phone = function(self)
		self:PopulateCalls(State.ui.containers.calls)
	end,
	profile = function(self)
		self:OpenProfile(State.ui.containers.profile)
	end,
	message = function(self)
		self:PopulateMessages(State.ui.containers.messages)
	end,
	contacts = function(self)
		self:PopulateContacts(State.ui.containers.contacts)
	end,
	contact_details = function(self)
		self:ShowContact(State.ui.containers.contact_details)
	end,
	items = function(self)
		self:PopulateItems(State.ui.containers.items)
	end,
	housing = function(self)
		if State.housing.owns_property then
			self:ShowHouseControls()
		else
			self:OpenHousing()
		end
	end,
	roommates = function(self)
		self:OpenRoommates()
	end,
	settings = function(self)
		self:OpenSettings(State.ui.containers.settings)
	end,
	shop = function(self)
		if State.shop.animating then return end
		self:PopulateShop(State.ui.containers.shop)
		self:AnimateShop(true)
	end,
	vehicles = function(self)
		self:PopulateVehicles(State.ui.containers.vehicles)
	end,
	emotes = function(self)
		self:PopulateEmotes(State.ui.containers.emotes)
	end,
	avatar = function(self)
		self:OpenAvatar()
	end
}

local CONFIRMATION_TYPES = {
	BLOCK_FROM_HOME = "block_from_home",
	DELETE_CONTACT = "delete_contact",
	END_CALL = "end_call",
	CLEAR_MESSAGES = "clear_messages",
	SELL_HOUSE = "sell_house",
	SELL_APARTMENT = "sell_apartment",
	TELEPORT_HOUSE = "teleport_house",
	TELEPORT_APARTMENT = "teleport_apartment",
	THROW_PARTY = "throw_party",
	SELECT_HOUSE = "select_house",
	RESET_AVATAR = "reset_avatar",
	DELETE_OUTFIT = "delete_outfit",
	OVERWRITE_OUTFIT = "overwrite_outfit",
	FIRE_ALARM_ACTIVATION = "fire_alarm_activation",
	LOCKDOWN_ACTIVATION = "lockdown_activation",
	CLAIM_APARTMENT = "claim_apartment",
	CLAIM_GROUP_REWARD = "claim_group_reward"
}

--[[ Confirmation Settings ]]
local CONFIRMATION_SETTINGS = {
	[CONFIRMATION_TYPES.BLOCK_FROM_HOME] = {
		message = function(data)
			return string.format("Are you sure you'd like to block @%s from your home?", data.displayName or "Unknown User")
		end,
		action = function(self)
			local notification = {
				title = "Blocked",
				message = "User has been blocked from your home",
				appId = "contact"
			}
			self:ReceiveNotification(notification)
		end
	},
	[CONFIRMATION_TYPES.DELETE_CONTACT] = {
		message = function(data)
			return string.format("Are you sure you want to delete @%s from your contacts?", data.displayName or "Unknown User")
		end,
		action = function(self)
			local notification = {
				title = "Deleted",
				message = "Contact has been deleted",
				appId = "contact"
			}
			self:ReceiveNotification(notification)
		end
	},
	[CONFIRMATION_TYPES.END_CALL] = {
		message = function(data)
			return "Are you sure you want to end this call?"
		end,
		action = function(self)
			Controllers.Event:FireServer("Phone.Call", { action = "end" })
		end
	},
	[CONFIRMATION_TYPES.CLEAR_MESSAGES] = {
		message = function(data)
			return "Are you sure you want to clear all messages?"
		end,
		action = function(self)
			local notification = {
				title = "Cleared",
				message = "All messages have been cleared",
				appId = "messages"
			}
			self:ReceiveNotification(notification)
		end
	},
	[CONFIRMATION_TYPES.SELL_HOUSE] = {
		message = function(data)
			return "Are you sure you'd like to sell your house?"
		end,
		action = function(self)
			Controllers.Event:FireServer("House.Sell", { propertyType = "house" })
		end
	},
	[CONFIRMATION_TYPES.SELL_APARTMENT] = {
		message = function(data)
			return "Are you sure you'd like to sell your apartment?"
		end,
		action = function(self)
			Controllers.Event:FireServer("House.Sell", { propertyType = "apartment" })
		end
	},
	[CONFIRMATION_TYPES.TELEPORT_HOUSE] = {
		message = function(data)
			return "Are you sure you'd like to teleport to your house?"
		end,
		action = function(self)
			Controllers.Event:FireServer("House.Teleport", { propertyType = "house" })
		end
	},
	[CONFIRMATION_TYPES.TELEPORT_APARTMENT] = {
		message = function(data)
			return "Are you sure you'd like to teleport to your apartment?"
		end,
		action = function(self)
			Controllers.Event:FireServer("House.Teleport", { propertyType = "apartment" })
		end
	},
	[CONFIRMATION_TYPES.THROW_PARTY] = {
		message = function(data)
			return "Are you sure you'd like to throw a party?"
		end,
		action = function(self)
			Controllers.Event:FireServer("House.Party", { action = "throw" })
		end
	},
	[CONFIRMATION_TYPES.SELECT_HOUSE] = {
		message = function(data)
			return string.format("Are you sure you'd like to select the %s?", data.houseName or "house")
		end,
		action = function(self, data)
			local plotId = State.housing.current_plot
			if not plotId then
				warn("No plot selected")
				return
			end

			Controllers.Event:FireServer("House.Plot", {
				plotId = plotId,
				houseType = data.houseId:gsub("Button", "")
			})
			self:ClosePhone()
		end
	},
	[CONFIRMATION_TYPES.RESET_AVATAR] = {
		message = function(data)
			return "Are you sure you want to reset your avatar to its original appearance?"
		end,
		action = function(self)
			Controllers.Event:FireServer("Catalog.Reset")
			task.wait(1.0)
			self:RefreshAvatarItemHotbar()
		end
	},
	[CONFIRMATION_TYPES.DELETE_OUTFIT] = {
		message = function(data)
			return string.format("Are you sure you want to delete '%s'?", data.outfitName or "this outfit")
		end,
		action = function(self, data)
			if data.outfitId then
				Controllers.Event:FireServer("Catalog.Outfit", {
					action = "delete",
					outfitId = data.outfitId
				})
			end
		end
	},
	[CONFIRMATION_TYPES.OVERWRITE_OUTFIT] = {
		message = function(data)
			return string.format("Are you sure you want to overwrite '%s' with your current outfit?", data.outfitName or "this outfit")
		end,
		action = function(self, data)
			if data.outfitId then
				Controllers.Event:FireServer("Catalog.Outfit", {
					action = "save",
					outfitId = data.outfitId,
					outfitName = data.outfitName
				})
			end
		end
	},
	[CONFIRMATION_TYPES.FIRE_ALARM_ACTIVATION] = {
		message = function(data)
			return "Are you sure you'd like to pull the fire alarms?"
		end,
		action = function(self, data)
			Controllers.Event:FireServer("Interact.Action", {
				action = "FireAlarm",
				fireAlarmInstance = data.fireAlarmInstance
			})
		end
	},
	[CONFIRMATION_TYPES.LOCKDOWN_ACTIVATION] = {
		message = function(data)
			return "Are you sure you'd like to activate lockdown?"
		end,
		action = function(self, data)
			Controllers.Event:FireServer("Interact.Action", {
				action = "Lockdown",
				lockdownInstance = data.lockdownInstance
			})
		end
	},
	[CONFIRMATION_TYPES.CLAIM_APARTMENT] = {
		message = function(data)
			return string.format("Are you sure you'd like to claim this apartment?")
		end,
		action = function(self, data)
			Controllers.Event:FireServer("Interact.Action", {
				action = "ClaimApartment",
				apartmentId = data.apartmentId,
				doorInstance = data.doorInstance
			})
		end
	},
	[CONFIRMATION_TYPES.CLAIM_GROUP_REWARD] = {
		message = function(data)
			return data.message or "Are you sure you want to claim your group reward?"
		end,
		action = function(self, data)
			if data.onConfirm then
				data.onConfirm()
			end
		end
	}
}

--[[ Listeners ]]
PhoneController.Listeners = {
	["Phone.Update"] = function(self, data)
		if data.action == "playerJoined" then
			self:InitializeData(data)
		elseif data.action == "appOpened" then
			if (State.phone.current_app ~= data.appId or data.forceRefresh) and not State.phone.transitioning then
				self:OpenApp(data.appId)
			end
		elseif data.action == "appClosed" then
			if State.phone.is_open and not State.phone.transitioning and State.phone.current_app ~= data.appId then
				self:CloseApp(data.appId)
			end
		elseif data.action == "notificationReceived" then
			self:ReceiveNotification(data.notification)
		elseif data.action == "showSlideNotification" then
			self:SlideNotification(data.notification.title, data.notification.message)
		elseif data.action == "confirmationReceived" then
			if data.notification and data.notification.confirmation then
				self:ShowConfirmation(data.notification.confirmation, data.notification, nil)
			end
		elseif data.action == "error" then
			local notification = {
				title = "Error",
				message = data.message or "An error occurred",
				appId = "settings"
			}
			self:ReceiveNotification(notification)
		elseif data.action == "permissionSet" then
			if data.targetUserId and data.permission then
				self:UpdatePermission(data.targetUserId, data.permission)
			end
		elseif data.action == "housePermissionsLoaded" then
			if data.permissions then
				if not State.roommates then
					State.roommates = {}
				end
				State.roommates.permissions = data.permissions
				for userId, permission in pairs(data.permissions) do
					self:UpdatePermission(userId, permission)
				end
			end
		elseif data.action == "itemEquipped" then
		elseif data.action == "itemUnequipped" then
			if data.itemName then
				self:RemoveTool(data.itemName)
			end
		end
	end,

	["Weather.Update"] = function(self, data)
		if data and data.data then
			State.weather.data = data.data
			local container = State.ui.containers.weather
			if container then
				self:UpdateWeather(container)
			end
		end
	end,

	["Catalog.Bundle"] = function(self, bundleInfo)
		if not bundleInfo then return end

		local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
		if not avatarGui then return end

		local bundleContainer = avatarGui:FindFirstChild("bundleContainer")
		if not bundleContainer then return end

		self:ShowBundleContainer(bundleContainer, bundleInfo)
	end,

	["Phone.Call"] = function(self, data)
		local action = data.action
		if action == "ringing" then
			if data.targetUserId and data.targetName then
				self:ShowCall(data.targetUserId, data.targetName, "Calling...")
			end
		elseif action == "incoming" then
			local settings = State.data.settings or {}
			local callsEnabled = settings.calls ~= false

			if not callsEnabled then
				Controllers.Event:FireServer("Phone.Call", { action = "decline" })
				return
			end

			if data.fromUserId and data.fromName then
				self:RecieveCall(data.fromUserId, data.fromName)
				self:StartRingtone()
			end
		elseif action == "connected" then
			if data.withUserId and data.withName then
				self:StartTimer(data.withUserId, data.withName)
			end
			self:StopRingtone()
		elseif action == "declined" then
			local reason = data.reason or "declined"
			if reason == "timeout" then
				local notification = {
					title = "Call Timeout",
					message = "Call timed out",
					appId = "phone"
				}
				self:ReceiveNotification(notification)
			end
			self:StopRingtone()
			self:HideCall()
		elseif action == "ended" then
			local reason = data.reason or "ended"
			if reason == "timeout" then
				local notification = {
					title = "Call Ended",
					message = "Call timed out",
					appId = "phone"
				}
				self:ReceiveNotification(notification)
			elseif reason == "player_left" then
				local notification = {
					title = "Call Ended",
					message = "Other player left the game",
					appId = "phone"
				}
				self:ReceiveNotification(notification)
			end
			self:StopRingtone()
			self:HideCall()
		elseif action == "error" then
			local reason = data.reason or "unknown_error"
			local errorMessages = {
				already_in_call = "You are already in a call",
				user_unavailable = "User is not available",
				user_busy = "User is busy",
				no_call_to_accept = "No call to accept",
				call_not_ringing = "Call is not ringing",
				no_call_to_decline = "No call to decline",
				no_call_to_end = "No call to end",
				call_not_found = "Call not found"
			}

			local message = errorMessages[reason] or "An error occurred"
			local notification = {
				title = "Call Error",
				message = message,
				appId = "phone"
			}
			self:ReceiveNotification(notification)
			self:StopRingtone()
			self:HideCall()
		end
	end,

	["Phone.Message"] = function(self, data)
		if not data or not data.action then return end
		if data.action == "thread" then
			if data.messages then
				self:RenderThread(data.messages)
			end
		elseif data.action == "new" then
			if data.message then
				self:ReceiveMessage(data.message)
			end
		elseif data.action == "cleared" then
			if data.threadId then
				self:ClearThread(data.threadId)
			end
		end
	end,

	["Phone.Bubble"] = function(self, data)
		if data and data.text then
			self:ShowBubble(data.text)
		end
	end,

	["Time.Day"] = function(self, data)
		if data and data.dayOfWeek then
			State.time.currentDayOfWeek = data.dayOfWeek
		end
	end,

	["House.Update"] = function(self, data)
		if data.action == "propertyOwned" then
			State.housing.owns_property = true
			State.housing.property_type = data.propertyType
			State.housing.current_plot = data.plotId

			if data.propertyType == "house" and data.plotId then
				self:ShowHouseControls()
			end
		elseif data.action == "propertySold" then
			State.housing.owns_property = false
			State.housing.property_type = nil
			State.housing.current_plot = nil
			State.housing.plot_cameras = nil
			State.housing.current_plot_index = 1
			State.housing.available_plots = nil

			self:HideHouseControls()
			self:OpenProperties()
		elseif data.action == "propertyClaimed" then
			self:SlideNotification(data.title, data.message)
		elseif data.action == "permissionsLoaded" then
			State.housing.permissions = data.permissions or {}
		elseif data.action == "partyInvite" then
			self:ShowParty(data.hostName, data.hostUserId)
		elseif data.action == "ShowPlot" then
			self:ShowPlot()
		elseif data.action == "showPlotSelection" then
			self:ShowPlot()
		elseif data.action == "plotsLoaded" then
			State.housing.available_plots = data.plots or {}
			State.housing.current_plot_index = 1
			if State.housing.plot_cameras and #State.housing.plot_cameras > 0 then
				self:UpdatePlotCamera(false)
			end
		elseif data.action == "plotCamerasLoaded" then
			State.housing.plot_cameras = data.cameras or {}
			if State.housing.available_plots and #State.housing.available_plots > 0 then
				self:UpdatePlotCamera(false)
			end
		elseif data.action == "plotSelected" then
			State.housing.current_plot = data.plotId
			if data.plotId and State.housing.available_plots then
				for i, plot in ipairs(State.housing.available_plots) do
					if plot.id == data.plotId then
						State.housing.current_plot_index = i
						break
					end
				end
			end
		elseif data.action == "loadPlots" then
			Controllers.Event:FireServer("House.Get", { type = "plots" })
		elseif data.action == "openCameras" then
			if data.cameras and #data.cameras > 0 then
				self:ShowCameraGui(data.cameras)
				self:ClosePhone()
			else
				local notification = {
					title = "No Cameras",
					message = "No security cameras found for this property.",
					appId = "housing"
				}
				self:ReceiveNotification(notification)
			end
		elseif data.action == "toggleLock" then
			State.housing.door_locked = data.locked
			self:UpdateLock()
		elseif data.action == "error" then
			local notification = {
				title = "Housing Error",
				message = data.message or "An error occurred with housing",
				appId = "housing"
			}
			self:ReceiveNotification(notification)
		end
	end,

	["House.Camera"] = function(self, data)
		if data.cameraType then
			self:SetCamera(data.cameraType, data.plotId)
		end
	end,

	["Catalog.Search"] = function(self, results, page)
		if results and type(results) == "table" then
			if State.current_app == "avatar" then
				local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
				if avatarGui then
					local currentContainer = self:GetCurrentAvatarContainer()
					if currentContainer then
						self:RenderCatalogItems(currentContainer, results, State.currentAvatarTab, State.currentAvatarSubTab)
					end
				end
			end
		end
	end,

	["Catalog.Api"] = function(self, bundleInfo)
		if bundleInfo and State.current_app == "avatar" then
			local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
			if avatarGui then
				local bundleContainer = avatarGui:FindFirstChild("bundleContainer")
				if bundleContainer then
					self:ShowBundleContainer(bundleContainer, bundleInfo)
				end
			end
		end
	end,

	["Catalog.Get"] = function(self, productInfo)
		if productInfo and productInfo.ProductId then
			Controllers.Event:FireServer("Market.Purchase", {
				purchaseType = "product",
				purchaseId = productInfo.ProductId
			})
		else
			warn("No product info found for asset")
		end
	end,

	["Catalog.Outfit"] = function(self, data)
		if data.action == "saved" then
			self:OnOutfitSaved(data.outfitId, data.outfitName)
		elseif data.action == "loaded" then
			self:OnOutfitLoaded(data.outfitId, data.outfitName)
		elseif data.action == "deleted" then
			self:OnOutfitDeleted(data.outfitId)
		elseif data.action == "list" then
			self:OnOutfitsList(data.outfits)
		end
	end,

	["Catalog.Limit"] = function(self, params)
		if params and params.accessoryType then
			self:ShowLimitNotification(params.accessoryType)
		end
	end,

	["Phone.Item"] = function(self, data)
		if not data or not data.itemName then return end

		local itemName = data.itemName
		local itemData = data.itemData
		local action = data.action

		if action == "equip" then
			if not State.inventory then
				State.inventory = {}
			end
			if not State.inventory[itemName] then
				State.inventory[itemName] = true
				self:AddTool(itemName, itemData)
			end

			if State.hotbar and State.hotbar.slots then
				for slotNumber, slotData in pairs(State.hotbar.slots) do
					if slotData.toolName == itemName and State.hotbar.toggled[slotNumber] then
						local equipToCharacter = slotData.toolData and slotData.toolData.Properties and slotData.toolData.Properties.EquipToCharacter == true
						if not equipToCharacter then
							self:EquipTool(itemName)
						end
						break
					end
				end
			end
		elseif action == "unequip" then
			if State.inventory and State.inventory[itemName] then
				State.inventory[itemName] = nil
				self:RemoveTool(itemName)
				self:UnequipTool(itemName)
			end
		end

		if State.phone.current_app == "items" then
			self:RefreshItems()
		end
	end,

	["Phone.Equip"] = function(self, data)
		if not data or not data.action then return end

		local targetPlayer = data.player
		local action = data.action

		self:HandlePhone(targetPlayer, action)
	end,

	["Market.Purchase"] = function(self, data)
		if not data or not data.success then return end

		if data.product and data.product.category == "Wallpaper" then
			local wallpaperId = data.product.name:lower():gsub(" wallpaper", "")

			if not State.data.phone then
				State.data.phone = {}
			end
			if not State.data.phone.wallpapers then
				State.data.phone.wallpapers = {}
			end

			State.data.phone.wallpapers[wallpaperId] = true

			local wallpaperContainer = State.ui.gui:FindFirstChild("wallpaperContainer")
			if wallpaperContainer then
				local wallpaperContent = wallpaperContainer:FindFirstChild("container")
				if wallpaperContent then
					self:SetupWallpapers(wallpaperContent, true)
				end
			end
		end
	end
}

--[[ Core Functions ]]
function PhoneController:Init(controllers, modules)
	Controllers = controllers
	Modules = modules
	local success = self:SetupGui()
	if not success then
		warn("PhoneController failed to initialize: SetupGui failed")
		return false
	end
	return true
end

function PhoneController:Start()
	self:SetupInput()
	self:SetupHotbar()
	return true
end

--[[ Gui Functions ]]
function PhoneController:SetupGui()
	local phoneGui = PlayerGui:WaitForChild("PhoneGui", 10)
	if not phoneGui then
		warn("PhoneGui not found in PlayerGui after timeout")
		return false
	end
	State.ui.gui = phoneGui

	local containerNames = {
		phone = "phoneContainer",
		home = "homeContainer",
		weather = "weatherContainer",
		profile = "profileContainer",
		call = "callContainer",
		calls = "callsListContainer",
		receive_call = "receiveCallContainer",
		messages = "messagesContainer",
		message_thread = "messageThreadContainer",
		contacts = "contactsListContainer",
		contact_details = "contactsContainer",
		roommates = "roommatesContainer",
		notifications = "notificationsContainer",
		settings = "settingsContainer",
		items = "itemsContainer",
		vehicles = "vehicleContainer",
		emotes = "emotesContainer",
		properties = "propertiesContainer",
		houseSelection = "houseSelectionContainer",
		houseControls = "houseControlsContainer",
		shop = "shopContainer"
	}

	for key, name in pairs(containerNames) do
		State.ui.containers[key] = phoneGui:FindFirstChild(name)
	end

	local originalPos = State.ui.containers.home.Position
	if originalPos.Y.Scale >= 1.0 then
		originalPos = UDim2.new(0.5, 0, 0.5, 0)
	end

	State.time.original_position = originalPos
	State.ui.original_positions["homeContainer"] = originalPos
	State.ui.original_sizes = State.ui.original_sizes or {}
	State.ui.original_sizes["homeContainer"] = State.ui.containers.home.Size
	State.ui.original_rotations = State.ui.original_rotations or {}
	State.ui.original_rotations["homeContainer"] = State.ui.containers.home.Rotation
	State.ui.containers.home.Position = UDim2.new(originalPos.X.Scale, originalPos.X.Offset, 1.5, 0)
	State.ui.containers.home.Visible = false

	self:SetupPhone()
	self:SetupClose()
	self:SetupContainers()
	self:SetupHome()
	self:SetupFooter()
	self:SetupTime()
	self:SetupCalls(State.ui.containers.calls)
	self:SetupCall(State.ui.containers.call)
	self:SetupReceiveCall(State.ui.containers.receive_call)
	self:SetupMessages(State.ui.containers.messages)
	self:SetupThreads(State.ui.containers.message_thread)
	self:SetupContacts(State.ui.containers.contacts)
	self:SetupProfile(State.ui.containers.profile)
	self:SetupSettings(State.ui.containers.settings)
	self:SetupHouseSelection(State.ui.containers.houseSelection)
	self:SetupHouseControls(State.ui.containers.houseControls)
	self:PopulateVehicles(State.ui.containers.vehicles)

	local plotGui = PlayerGui:FindFirstChild("PlotGui")
	if plotGui then
		plotGui.Enabled = false
	end

	local camera = workspace.CurrentCamera
	if camera then
		Utility.Camera.Unlock(camera)
	end

	self:RequestWeather()
	local lockedContainer = State.ui.gui:FindFirstChild("lockedContainer")
	if lockedContainer then
		self:SetupLock(lockedContainer)
		State.ui.original_positions["lockedContainer"] = lockedContainer.Position
		lockedContainer.Visible = false
	end

	local notificationBannerContainer = State.ui.gui:FindFirstChild("notificationBannerContainer")
	if notificationBannerContainer then
		notificationBannerContainer.Visible = true
		notificationBannerContainer.ZIndex = 1000
		local notificationBanner = notificationBannerContainer:FindFirstChild("notificationBanner")
		if notificationBanner then
			notificationBanner.Visible = false
			State.ui.original_positions["notificationBanner"] = notificationBanner.Position
		end
	end

	State.ui.containers.phone.Visible = true
	State.ui.gui.Enabled = true

	Players.PlayerAdded:Connect(function(player)
		self:RefreshLists()
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:RefreshLists()
	end)

	return true
end

function PhoneController:RefreshLists()
	if State.phone.current_app == "contacts" then
		local contactsContainer = State.ui.containers.contacts
		if contactsContainer and contactsContainer.Visible then
			self:PopulateContacts(contactsContainer)
		end
	elseif State.phone.current_app == "calls" then
		local callsContainer = State.ui.containers.calls
		if callsContainer and callsContainer.Visible then
			self:PopulateCalls(callsContainer)
		end
	elseif State.phone.current_app == "messages" then
		local messagesContainer = State.ui.containers.messages
		if messagesContainer and messagesContainer.Visible then
			self:PopulateMessages(messagesContainer)
		end
	elseif State.phone.current_app == "roommates" then
		local roommatesContainer = State.ui.gui:FindFirstChild("roommatesContainer")
		if roommatesContainer and roommatesContainer.Visible then
			self:PopulateRoommates(roommatesContainer)
		end
	end
end

function PhoneController:SetupLock(lockedContainer)
	local footer = lockedContainer:FindFirstChild("footer")
	if footer then
		local swipeToOpenButton = footer:FindFirstChild("swipeToOpenButton")
		if swipeToOpenButton then
			Utility.Preset.SetupButton(swipeToOpenButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:UnlockPhone()
				end
			})

			State.ui.lockedSwipeButton = swipeToOpenButton
		end
	end

	local timeDateBase = lockedContainer:FindFirstChild("time&dateBase")
	if timeDateBase then
		local dayText = timeDateBase:FindFirstChild("dayText")
		local timeText = timeDateBase:FindFirstChild("timeText")

		if dayText then
			State.time.lockedDayLabel = dayText
		end
		if timeText then
			State.time.lockedTimeLabel = timeText
		end
	end

	local mainFrames = {}
	for _, child in pairs(lockedContainer:GetChildren()) do
		if child.Name == "main" then
			table.insert(mainFrames, child)
		end
	end

	for i, main in ipairs(mainFrames) do
		local weatherIcon = main:FindFirstChild("weatherIcon")
		if weatherIcon then
			State.weather.icons.locked = weatherIcon
		end
	end

	self:SetupSwipe(lockedContainer)
	self:StartTime()
end

function PhoneController:SetupSwipe(lockedContainer)
	local UserInputService = game:GetService("UserInputService")
	local startPos = nil
	local isDragging = false
	local swipeThreshold = 150
	local minSwipeTime = 0.1
	local startTime = nil

	lockedContainer.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			startPos = input.Position
			startTime = tick()
			isDragging = true

			local swipeButton = State.ui.lockedSwipeButton
			if swipeButton then
				Utility.Controller.To(swipeButton, {
					ImageTransparency = 0.7
				}, {
					duration = 0.1,
					easingStyle = Utility.Controller.Easing.Linear
				})
			end
		end
	end)

	lockedContainer.InputChanged:Connect(function(input)
		if not isDragging or not startPos or not startTime then return end

		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local currentPos = input.Position
			local deltaX = currentPos.X - startPos.X
			local currentTime = tick()
			local timeElapsed = currentTime - startTime

			if deltaX > swipeThreshold and timeElapsed > minSwipeTime then
				isDragging = false
				startPos = nil
				startTime = nil
				Utility.Sound.Play("UI.MOUSE_CLICK")
				self:UnlockPhone()
			end
		end
	end)

	lockedContainer.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDragging = false
			startPos = nil
			startTime = nil

			local swipeButton = State.ui.lockedSwipeButton
			if swipeButton then
				Utility.Controller.To(swipeButton, {
					ImageTransparency = 0
				}, {
					duration = 0.2,
					easingStyle = Utility.Controller.Easing.Linear
				})
			end
		end
	end)
end

function PhoneController:UnlockPhone()
	State.phone.is_locked = false

	local lockedContainer = State.ui.gui:FindFirstChild("lockedContainer")
	if lockedContainer then
		lockedContainer.Visible = false
	end

	if State.ui.containers.home then
		local home = State.ui.containers.home
		home.Position = State.time.original_position
		home.Visible = true
	end

	self:ProcessNotifications()
end

function PhoneController:SetupTime()
	local homeContainer = State.ui.containers.home
	if homeContainer then
		local top = homeContainer:FindFirstChild("top")
		if top then
			local timeBase = top:FindFirstChild("timeBase")
			if timeBase then
				local timeText = timeBase:FindFirstChild("timeText")
				if timeText then
					State.time.label = timeText
					self:StartTime()
				end
			end
		end
	end
end

function PhoneController:SetPhoneButton(enabled)
	local phoneButton = State.ui.containers.phone and State.ui.containers.phone:FindFirstChild("phoneButton")
	if phoneButton then
		phoneButton.Visible = enabled
		phoneButton.Active = enabled

		local phoneIcon = phoneButton:FindFirstChild("phoneIcon")
		if phoneIcon then
			phoneIcon.Active = enabled
		end
	end
end

function PhoneController:SetupPhone()
	local phoneButton = State.ui.containers.phone:FindFirstChild("phoneButton")
	if phoneButton then
		local phoneIcon = phoneButton:FindFirstChild("phoneIcon")
		if phoneIcon then
			Utility.Preset.SetupButton(phoneIcon, {
				sound = true,
				hover = false,
				press = false,
				onClick = function()
					self:TogglePhone()
				end
			})

			local uiScale = phoneIcon:FindFirstChildOfClass("UIScale")
			if not uiScale then
				uiScale = Instance.new("UIScale")
				uiScale.Scale = 1
				uiScale.Parent = phoneIcon
			end

			local activeTweens = {}
			local initialRotation = phoneIcon.Rotation
			local function stopTweens()
				for _, tw in pairs(activeTweens) do
					pcall(function()
						tw:Cancel()
					end)
				end
				activeTweens = {}
			end

			phoneIcon.MouseEnter:Connect(function()
				stopTweens()
				activeTweens.rot = Utility.Controller.To(phoneIcon, { Rotation = initialRotation + 10 }, {
					duration = 0.15,
					easingStyle = Utility.Controller.Easing.Back,
					easingDirection = Utility.Controller.Easing.Out
				})
				activeTweens.scale = Utility.Controller.To(uiScale, { Scale = 1.08 }, {
					duration = 0.15,
					easingStyle = Utility.Controller.Easing.Back,
					easingDirection = Utility.Controller.Easing.Out
				})
			end)

			phoneIcon.MouseLeave:Connect(function()
				stopTweens()
				activeTweens.rot = Utility.Controller.To(phoneIcon, { Rotation = initialRotation }, {
					duration = 0.18,
					easingStyle = Utility.Controller.Easing.Back,
					easingDirection = Utility.Controller.Easing.In
				})
				activeTweens.scale = Utility.Controller.To(uiScale, { Scale = 1 }, {
					duration = 0.18,
					easingStyle = Utility.Controller.Easing.Back,
					easingDirection = Utility.Controller.Easing.In
				})
			end)

			phoneIcon.MouseButton1Down:Connect(function()
				stopTweens()
				activeTweens.scale = Utility.Controller.To(uiScale, { Scale = 0.92 }, {
					duration = 0.06,
					easingStyle = Utility.Controller.Easing.Linear,
					easingDirection = Utility.Controller.Easing.Out
				})
			end)

			phoneIcon.MouseButton1Up:Connect(function()
				stopTweens()
				local popTween = Utility.Controller.To(uiScale, { Scale = 1.14 }, {
					duration = 0.08,
					easingStyle = Utility.Controller.Easing.Back,
					easingDirection = Utility.Controller.Easing.Out
				})
				popTween.Completed:Once(function()
					activeTweens.scale = Utility.Controller.To(uiScale, { Scale = 1 }, {
						duration = 0.12,
						easingStyle = Utility.Controller.Easing.Back,
						easingDirection = Utility.Controller.Easing.In
					})
				end)
				activeTweens.scale = popTween
			end)
		end
	end
end

function PhoneController:SetupClose()
	local closeButton = State.ui.containers.phone:FindFirstChild("closeButton")
	if closeButton then
		closeButton.Visible = false
		Utility.Preset.SetupButton(closeButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:ClosePhone()
			end
		})
	end
end

function PhoneController:SetupContainers()
	for appId, containerName in pairs(PHONE_APPS) do
		local container = State.ui.gui:FindFirstChild(containerName)
		if container then
			State.phone.open_apps[appId] = container
			if container:IsA("GuiObject") then
				if containerName == "homeContainer" and State.ui.original_positions[containerName] then
				else
					State.ui.original_positions[containerName] = container.Position
					State.ui.original_positions[containerName .. "Size"] = container.Size
				end
			end
			container.Visible = false
		end
	end

	local callContainer = State.ui.gui:FindFirstChild("callContainer")
	if callContainer and callContainer:IsA("GuiObject") then
		State.ui.original_positions["callContainer"] = callContainer.Position
		State.ui.original_positions["callContainerSize"] = callContainer.Size
		callContainer.Visible = false
	end

	local receiveCallContainer = State.ui.gui:FindFirstChild("receiveCallContainer")
	if receiveCallContainer and receiveCallContainer:IsA("GuiObject") then
		State.ui.original_positions["receiveCallContainer"] = receiveCallContainer.Position
		State.ui.original_positions["receiveCallContainerSize"] = receiveCallContainer.Size
		receiveCallContainer.Visible = false
	end

	local contactsContainer = State.ui.gui:FindFirstChild("contactsContainer")
	if contactsContainer and contactsContainer:IsA("GuiObject") then
		State.ui.original_positions["contactsContainer"] = contactsContainer.Position
		State.ui.original_positions["contactsContainerSize"] = contactsContainer.Size
		contactsContainer.Visible = false
	end

	local houseControlsContainer = State.ui.gui:FindFirstChild("houseControlsContainer")
	if houseControlsContainer and houseControlsContainer:IsA("GuiObject") then
		State.ui.original_positions["houseControlsContainer"] = houseControlsContainer.Position
		State.ui.original_positions["houseControlsContainerSize"] = houseControlsContainer.Size
		houseControlsContainer.Visible = false
	end
end

function PhoneController:SetupHome()
	local homeContainer = State.ui.containers.home
	if homeContainer then
		local function wireButtons(parent)
			if not parent then return end
			for _, child in pairs(parent:GetChildren()) do
				if child:IsA("ImageButton") and child.Name:match("App$") then
					local appId = child.Name:gsub("App$", "")
					self:SetupAppButton(child, appId)
				end
			end
		end

		wireButtons(homeContainer:FindFirstChild("main"))
		wireButtons(homeContainer:FindFirstChild("footer"))
	end
end

function PhoneController:SetupAppButton(button, appId)
	local base = button:FindFirstChild("base")
	local targetElement = base or button

	if appId == "shop" then
		State.shop.button = button
	end

	if base then
		Utility.Preset.SetupButton(button, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				if not State.phone.app_opening and State.phone.current_app == "home" then
					if appId == "shop" and State.shop.animating then
						return
					end
					if appId == "housing" and State.housing.owns_property then
						self:ShowHouseControls()
					else
						self:OpenApp(appId)
					end
				end
			end,
			onHover = function()
				if not State.phone.app_opening and State.phone.current_app == "home" and not (appId == "shop" and State.shop.animating) then
					Utility.Controller.To(targetElement, {
						Size = UDim2.new(1.05, 0, 1.05, 0)
					}, {
						duration = 0.1,
						easingStyle = Utility.Controller.Easing.Circular,
						easingDirection = Utility.Controller.Easing.Out
					})
				end
			end,
			onLeave = function()
				if not State.phone.app_opening and State.phone.current_app == "home" and not (appId == "shop" and State.shop.animating) then
					Utility.Controller.To(targetElement, {
						Size = UDim2.new(1, 0, 1, 0)
					}, {
						duration = 0.1,
						easingStyle = Utility.Controller.Easing.Exponential,
						easingDirection = Utility.Controller.Easing.Out
					})
				end
			end,
			onPress = function()
				if not State.phone.app_opening and State.phone.current_app == "home" and not (appId == "shop" and State.shop.animating) then
					Utility.Controller.To(targetElement, {
						Size = UDim2.new(0.9, 0, 0.9, 0)
					}, {
						duration = 0.1,
						easingStyle = Utility.Controller.Easing.Exponential,
						easingDirection = Utility.Controller.Easing.Out
					})
				end
			end,
			onRelease = function()
				if not (appId == "shop" and State.shop.animating) then
					Utility.Controller.To(targetElement, {
						Size = UDim2.new(1.05, 0, 1.05, 0)
					}, {
						duration = 0.2,
						easingStyle = Utility.Controller.Easing.Back,
						easingDirection = Utility.Controller.Easing.Out
					})
				end
			end
		})
	else
		Utility.Preset.SetupButton(button, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				if not State.phone.app_opening and State.phone.current_app == "home" then
					if appId == "shop" and State.shop.animating then
						return
					end
					self:OpenApp(appId)
				end
			end
		})
	end
end

function PhoneController:SetupFooter()
	local function setupHomeButton(container)
		if not container then return end
		local footer = container:FindFirstChild("footer")
		if footer then
			local homeButton = footer:FindFirstChild("homeButton")
			if homeButton then
				Utility.Preset.SetupButton(homeButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						self:GoHome()
					end
				})
			end
		end
	end

	for _, container in pairs(State.phone.open_apps) do
		setupHomeButton(container)
	end
end

function PhoneController:SetupCalls(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if content then
		self:PopulateCalls(container)
	end

	local contactsButton = container:FindFirstChild("contactsButton")
	if contactsButton then
		Utility.Preset.SetupButton(contactsButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:OpenApp("contacts")
			end
		})
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:SetupCall(container)
	if not container then return end

	self:CleanupCall()

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end

	local content = container:FindFirstChild("container")
	if content then
		local endBase = content:FindFirstChild("endBase")
		if endBase then
			local endButton = endBase:FindFirstChild("endButton")
			if endButton then
				Utility.Preset.SetupButton(endButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						Controllers.Event:FireServer("Phone.Call", { action = "end" })
					end
				})
			end
		end
	end
end

function PhoneController:SetupReceiveCall(container)
	if not container then return end

	self:CleanupCall()

	local content = container:FindFirstChild("container")
	if content then
		local endBases = {}
		for _, child in pairs(content:GetChildren()) do
			if child.Name == "endBase" then
				table.insert(endBases, child)
			end
		end

		if endBases[1] then
			local endButton = endBases[1]:FindFirstChild("endButton")
			if endButton then
				local cleanup = Utility.Preset.SetupButton(endButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						Controllers.Event:FireServer("Phone.Call", { action = "decline" })
					end
				})
				table.insert(State.phone.call_connections, cleanup)
			end
		end

		local acceptBase = content:FindFirstChild("acceptBase")
		if acceptBase then
			local acceptButton = acceptBase:FindFirstChild("acceptButton")
			if acceptButton then
				Utility.Preset.SetupButton(acceptButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						Controllers.Event:FireServer("Phone.Call", { action = "accept" })
					end
				})
			end
		end
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:SetupMessages(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if content then
		self:PopulateMessages(container)
	end

	local searchBar = container:FindFirstChild("searchBar")
	if searchBar and searchBar:IsA("TextBox") then
		searchBar.Changed:Connect(function()
			self:PopulateMessages(container, searchBar.Text)
		end)
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:SetupContacts(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if content then
		self:PopulateContacts(container)
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:PopulateRoommates(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if not content then return end

	local housePermissionsOptionsBase = container:FindFirstChild("housePermissionsOptionsBase")
	if housePermissionsOptionsBase then
		housePermissionsOptionsBase.Visible = false
		housePermissionsOptionsBase.ZIndex = 10
	end

	local ownerInformation = content:FindFirstChild("ownerInformation")
	if ownerInformation then
		local playerNameText = ownerInformation:FindFirstChild("playerNameText")
		if playerNameText and playerNameText:IsA("TextLabel") then
			playerNameText.Text = LocalPlayer:GetAttribute("NAME") or LocalPlayer.DisplayName or LocalPlayer.Name
		end

		local housePermissionsButton = ownerInformation:FindFirstChild("housePermissionsButton")
		if housePermissionsButton then
			local ownerText = housePermissionsButton:FindFirstChild("ownerText")
			if ownerText and ownerText:IsA("TextLabel") then
				ownerText.Text = "Owner"
			end
		end
	end

	local playerInformationTemplate
	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("Frame") and child.Name == "playerInformation" then
			playerInformationTemplate = child
			break
		end
	end

	if not playerInformationTemplate then return end

	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("Frame") and child.Name == "playerInformation" and child ~= playerInformationTemplate then
			child:Destroy()
		end
	end

	playerInformationTemplate.Visible = false

	local players = Players:GetPlayers()
	for _, player in ipairs(players) do
		if player ~= LocalPlayer then
			local playerInfo = playerInformationTemplate:Clone()
			playerInfo.Name = "playerInformation"
			playerInfo.Visible = true

			local playerNameText = playerInfo:FindFirstChild("playerNameText")
			if playerNameText and playerNameText:IsA("TextLabel") then
				playerNameText.Text = player:GetAttribute("NAME") or player.DisplayName or player.Name
			end

			local housePermissionsBase = playerInfo:FindFirstChild("housePermissionsBase")
			if housePermissionsBase then
				local noneText = housePermissionsBase:FindFirstChild("noneText")
				if noneText and noneText:IsA("TextLabel") then
					local currentPermission = State.roommates and State.roommates.permissions and State.roommates.permissions[tostring(player.UserId)] or "none"
					local permissionText = {
						blocked = "Blocked",
						none = "None",
						guest = "Guest",
						roommate = "Roommate"
					}
					noneText.Text = permissionText[currentPermission] or "None"
				end

				local housePermissionsButton = housePermissionsBase:FindFirstChild("housePermissionsButton")
				if housePermissionsButton then
					Utility.Preset.SetupButton(housePermissionsButton, {
						sound = true,
						hover = true,
						press = true,
						onClick = function()
							self:TogglePermissionsDropdown(player.UserId)
						end
					})
				end
			end

			playerInfo.Parent = content
		end
	end

	self:SetupPermissionsDropdown(content)

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:SetupPermissionsDropdown(content)
	local roommatesContainer = State.ui.gui:FindFirstChild("roommatesContainer")
	if not roommatesContainer then return end

	local housePermissionsOptionsBase = roommatesContainer:FindFirstChild("housePermissionsOptionsBase")
	if not housePermissionsOptionsBase then return end

	for _, cleanup in pairs(State.phone.roommate_dropdown_connections or {}) do
		if cleanup then
			cleanup()
		end
	end
	State.phone.roommate_dropdown_connections = {}

	housePermissionsOptionsBase.Visible = false
	housePermissionsOptionsBase.ZIndex = 10

	local blockedButton = housePermissionsOptionsBase:FindFirstChild("blockedButton")
	if blockedButton then
		local cleanup = Utility.Preset.SetupButton(blockedButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:SetPermission(State.housing.selectedUserId, "blocked")
				housePermissionsOptionsBase.Visible = false
				self:PopulateRoommates(State.ui.gui:FindFirstChild("roommatesContainer"))
			end
		})
		if cleanup then
			table.insert(State.phone.roommate_dropdown_connections, cleanup)
		end
	end

	local noneButton = housePermissionsOptionsBase:FindFirstChild("noneButton")
	if noneButton then
		local cleanup = Utility.Preset.SetupButton(noneButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:SetPermission(State.housing.selectedUserId, "none")
				housePermissionsOptionsBase.Visible = false
				self:PopulateRoommates(State.ui.gui:FindFirstChild("roommatesContainer"))
			end
		})
		if cleanup then
			table.insert(State.phone.roommate_dropdown_connections, cleanup)
		end
	end

	local guestButton = housePermissionsOptionsBase:FindFirstChild("guestButton")
	if guestButton then
		local cleanup = Utility.Preset.SetupButton(guestButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:SetPermission(State.housing.selectedUserId, "guest")
				housePermissionsOptionsBase.Visible = false
				self:PopulateRoommates(State.ui.gui:FindFirstChild("roommatesContainer"))
			end
		})
		if cleanup then
			table.insert(State.phone.roommate_dropdown_connections, cleanup)
		end
	end

	local roommateButton = housePermissionsOptionsBase:FindFirstChild("roommateButton")
	if roommateButton then
		local cleanup = Utility.Preset.SetupButton(roommateButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:SetPermission(State.housing.selectedUserId, "roommate")
				housePermissionsOptionsBase.Visible = false
				self:PopulateRoommates(State.ui.gui:FindFirstChild("roommatesContainer"))
			end
		})
		if cleanup then
			table.insert(State.phone.roommate_dropdown_connections, cleanup)
		end
	end
end

function PhoneController:TogglePermissionsDropdown(userId)
	State.housing.selectedUserId = userId

	local clickedPlayerInfo = nil
	local roommatesContainer = State.ui.gui:FindFirstChild("roommatesContainer")
	if not roommatesContainer then return end

	local content = roommatesContainer:FindFirstChild("container")
	if not content then return end

	local housePermissionsOptionsBase = roommatesContainer:FindFirstChild("housePermissionsOptionsBase")
	if not housePermissionsOptionsBase then return end

	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("Frame") and child.Name == "playerInformation" then
			local playerNameText = child:FindFirstChild("playerNameText")
			if playerNameText then
				local playerName = playerNameText.Text
				for _, player in pairs(Players:GetPlayers()) do
					if player.UserId == userId then
						local displayName = player:GetAttribute("NAME") or player.DisplayName or player.Name
						if displayName == playerName then
							clickedPlayerInfo = child
							break
						end
					end
				end
			end
		end
	end

	housePermissionsOptionsBase.Visible = not housePermissionsOptionsBase.Visible
end

function PhoneController:SetPermission(userId, permission)
	if not userId or not permission then return end

	if not State.roommates then
		State.roommates = {}
	end
	if not State.roommates.permissions then
		State.roommates.permissions = {}
	end

	State.roommates.permissions[tostring(userId)] = permission

	self:UpdatePermission(userId, permission)

	Controllers.Event:FireServer("House.Permission", {
		action = "setPermission",
		targetUserId = userId,
		permission = permission
	})
end

function PhoneController:UpdatePermission(userId, permission)
	local roommatesContainer = State.ui.gui:FindFirstChild("roommatesContainer")
	if not roommatesContainer then return end

	local content = roommatesContainer:FindFirstChild("container")
	if not content then return end

	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("Frame") and child.Name == "playerInformation" then
			local playerNameText = child:FindFirstChild("playerNameText")
			if playerNameText and playerNameText:IsA("TextLabel") then
				local player = Players:GetPlayerByUserId(userId)
				if player and (player:GetAttribute("NAME") or player.DisplayName or player.Name) == playerNameText.Text then
					local housePermissionsBase = child:FindFirstChild("housePermissionsBase")
					if housePermissionsBase then
						local noneText = housePermissionsBase:FindFirstChild("noneText")
						if noneText and noneText:IsA("TextLabel") then
							local permissionText = {
								blocked = "Blocked",
								none = "None",
								guest = "Guest",
								roommate = "Roommate"
							}
							noneText.Text = permissionText[permission] or "None"
						end
					end
					break
				end
			end
		end
	end
end

function PhoneController:SetupThreads(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if content then
	end

	local content = container:FindFirstChild("container")
	local messageBar = container:FindFirstChild("messageBar")

	if messageBar and messageBar:IsA("TextBox") then
		messageBar.ClearTextOnFocus = false

		local function ClampMessage()
			local text = messageBar.Text or ""
			local maxLength = MESSAGE_LIMIT_ENABLED and MESSAGE_LIMIT_LENGTH or MESSAGE_UNLIMITED_LENGTH

			if #text > maxLength then
				messageBar.Text = string.sub(text, 1, maxLength)
				text = messageBar.Text
				messageBar.CursorPosition = #text + 1
			end
		end

		ClampMessage()
		messageBar:GetPropertyChangedSignal("Text"):Connect(ClampMessage)

		messageBar.FocusLost:Connect(function(enterPressed)
			if enterPressed and #messageBar.Text > 0 and State.messages.current.user_id then
				local text = messageBar.Text
				messageBar.Text = ""

				local targetUserId = State.messages.current.user_id
				if targetUserId == LocalPlayer.UserId and game:GetService("RunService"):IsStudio() then
					local sentMessage = {
						fromUserId = LocalPlayer.UserId,
						text = text,
						timestamp = os.time(),
						threadId = State.messages.current.thread_id
					}
					self:ReceiveMessage(sentMessage)

					local receivedMessage = {
						fromUserId = LocalPlayer.UserId,
						text = text,
						timestamp = os.time() + 1,
						threadId = State.messages.current.thread_id,
						isReceived = true
					}
					self:ReceiveMessage(receivedMessage)
				else
					Controllers.Event:FireServer("Phone.Message", {
						action = "send",
						targetUserId = State.messages.current.user_id,
						text = text
					})
				end
			end
		end)
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end

		local backButton = footer:FindFirstChild("backButton")
		if backButton then
			Utility.Preset.SetupButton(backButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:OpenApp("messages")
				end
			})
		end
	end
end

function PhoneController:SetupProfile(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if not content then return end

	local roleplayNameBase = content:FindFirstChild("roleplayNameBase")
	local roleplayBioBase = content:FindFirstChild("roleplayBioBase")
	local saveButton = content:FindFirstChild("saveButton")
	local currentRoleBase = content:FindFirstChild("currentRoleBase")
	local changeRoleButton = content:FindFirstChild("changeRoleButton")

	if roleplayNameBase then
		local nameBox = roleplayNameBase:FindFirstChild("roleplayNameTextBox")
		local countText = roleplayNameBase:FindFirstChild("characterCountText")
		if nameBox and nameBox:IsA("TextBox") then
			nameBox.ClearTextOnFocus = false
			local function ClampCount()
				local t = nameBox.Text or ""
				if #t > NAME_MAX then
					nameBox.Text = string.sub(t, 1, NAME_MAX)
					t = nameBox.Text
					nameBox.CursorPosition = #t + 1
				end
				if countText and countText:IsA("TextLabel") then
					countText.Text = tostring(#t)
					if #t >= NAME_MAX then
						countText.TextColor3 = Color3.fromRGB(200, 100, 100)
					else
						countText.TextColor3 = Color3.fromRGB(100, 100, 100)
					end
				end
			end
			ClampCount()
			nameBox:GetPropertyChangedSignal("Text"):Connect(ClampCount)
		end
	end

	if roleplayBioBase then
		local bioBox = roleplayBioBase:FindFirstChild("roleplayBioTextBox")
		local countText = roleplayBioBase:FindFirstChild("characterCountText")
		if bioBox and bioBox:IsA("TextBox") then
			bioBox.ClearTextOnFocus = false
			local function ClampCount()
				local t = bioBox.Text or ""
				if #t > BIO_MAX then
					bioBox.Text = string.sub(t, 1, BIO_MAX)
					t = bioBox.Text
					bioBox.CursorPosition = #t + 1
				end
				if countText and countText:IsA("TextLabel") then
					countText.Text = tostring(#t)
					if #t >= BIO_MAX then
						countText.TextColor3 = Color3.fromRGB(200, 100, 100)
					else
						countText.TextColor3 = Color3.fromRGB(100, 100, 100)
					end
				end
			end
			ClampCount()
			bioBox:GetPropertyChangedSignal("Text"):Connect(ClampCount)
		end
	end

	if saveButton and (saveButton:IsA("TextButton") or saveButton:IsA("ImageButton")) then
		Utility.Preset.SetupButton(saveButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				local profile = self:GetProfile()
				local nameText = ""
				local bioText = ""
				if roleplayNameBase then
					local nameBox = roleplayNameBase:FindFirstChild("roleplayNameTextBox")
					if nameBox and nameBox:IsA("TextBox") then
						nameText = nameBox.Text
					end
				end
				if roleplayBioBase then
					local bioBox = roleplayBioBase:FindFirstChild("roleplayBioTextBox")
					if bioBox and bioBox:IsA("TextBox") then
						bioText = bioBox.Text
					end
				end
				profile.roleplayName = string.sub(nameText, 1, NAME_MAX)
				profile.roleplayBio = string.sub(bioText, 1, BIO_MAX)
				self:UpdateProfile(profile)
			end
		})
	end

	if currentRoleBase then
		local freshmenRoleButton = currentRoleBase:FindFirstChild("freshmenRoleButton")
		if freshmenRoleButton and freshmenRoleButton:IsA("TextButton") then
			local freshmenText = freshmenRoleButton:FindFirstChild("freshmenText")
			local stroke = freshmenRoleButton:FindFirstChildOfClass("UIStroke")
			local gradient = freshmenRoleButton:FindFirstChildOfClass("UIGradient")

			local function ApplyRole(roleName: string)
				if freshmenText and freshmenText:IsA("TextLabel") then
					freshmenText.Text = roleName
				end
				local colors = ROLE_COLORS[roleName]
				if colors then
					if stroke then
						stroke.Color = colors.Stroke
					end
					if gradient then
						gradient.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, colors.Stroke),
							ColorSequenceKeypoint.new(1, colors.Color)
						})
					end
				end
			end

			local liveRole = Players.LocalPlayer:GetAttribute("ROLE")
			if type(liveRole) ~= "string" or liveRole == "" then
				local prof = self:GetProfile() or {}
				liveRole = prof.currentRole or "Freshmen"
			end
			ApplyRole(liveRole)

			Players.LocalPlayer:GetAttributeChangedSignal("ROLE"):Connect(function()
				local newRole = Players.LocalPlayer:GetAttribute("ROLE") or ""
				if newRole ~= "" then
					ApplyRole(newRole)
				end
			end)
		end
	end

	if changeRoleButton and (changeRoleButton:IsA("TextButton") or changeRoleButton:IsA("ImageButton")) then
		Utility.Preset.SetupButton(changeRoleButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:HandleRoleChange(container)
			end
		})
	end
end

function PhoneController:SetupSettings(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if not content then return end

	local playerInformation = content:FindFirstChild("playerInformation")
	if playerInformation then
		local profileImage = playerInformation:FindFirstChild("profileImage") or playerInformation:FindFirstChild("contactIcon")
		local playerNameText = playerInformation:FindFirstChild("playerNameText")

		if profileImage and profileImage:IsA("ImageLabel") then
			local success, thumbnailUrl = pcall(function()
				return Players:GetUserThumbnailAsync(Players.LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
			end)
			if success then
				profileImage.Image = thumbnailUrl
			end
		end

		if playerNameText and playerNameText:IsA("TextLabel") then
			playerNameText.Text = Players.LocalPlayer:GetAttribute("NAME") or Players.LocalPlayer.DisplayName or Players.LocalPlayer.Name
		end
	end

	local wallpaperButton = content:FindFirstChild("wallpaperButton")
	if wallpaperButton and (wallpaperButton:IsA("TextButton") or wallpaperButton:IsA("ImageButton")) then
		Utility.Preset.SetupButton(wallpaperButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:OpenApp("wallpaper")
			end
		})
	end

	local wallpaperContainer = State.ui.gui:FindFirstChild("wallpaperContainer")
	if wallpaperContainer then
		local wallpaperContent = wallpaperContainer:FindFirstChild("container")
		if wallpaperContent then
			self:SetupWallpapers(wallpaperContent)
		end
	end

	local notificationsButton = content:FindFirstChild("notificationsButton")
	if notificationsButton and (notificationsButton:IsA("TextButton") or notificationsButton:IsA("ImageButton")) then
		Utility.Preset.SetupButton(notificationsButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:OpenApp("notifications")
			end
		})
	end

	local notificationsContainer = State.ui.gui:FindFirstChild("notificationsContainer")
	if notificationsContainer then
		local notificationsContent = notificationsContainer:FindFirstChild("container")
		if notificationsContent then
			local messagesButton = notificationsContent:FindFirstChild("messagesButton")
			if messagesButton then
				local disabledBase = messagesButton:FindFirstChild("disabledBase")
				local disabledButton = disabledBase and disabledBase:FindFirstChild("disabledButton")

				if disabledBase then disabledBase.Visible = true end
				if disabledButton and (disabledButton:IsA("TextButton") or disabledButton:IsA("ImageButton")) then
					Utility.Preset.SetupButton(disabledButton, {
						sound = true,
						hover = true,
						press = true,
						onClick = function()
							self:ToggleSetting("messages", true, "toggleMessages")
						end
					})
				end
			end

			local callsButton = notificationsContent:FindFirstChild("callsButton")
			if callsButton then
				local disabledBase = callsButton:FindFirstChild("disabledBase")
				local disabledButton = disabledBase and disabledBase:FindFirstChild("disabledButton")

				if disabledBase then disabledBase.Visible = true end
				if disabledButton and (disabledButton:IsA("TextButton") or disabledButton:IsA("ImageButton")) then
					Utility.Preset.SetupButton(disabledButton, {
						sound = true,
						hover = true,
						press = true,
						onClick = function()
							self:ToggleSetting("calls", true, "toggleCalls")
						end
					})
				end
			end

			local doorbellButton = notificationsContent:FindFirstChild("doorbellButton")
			if doorbellButton then
				local enableBase = doorbellButton:FindFirstChild("enableBase")
				local enableButton = enableBase and enableBase:FindFirstChild("enableButton")

				if enableBase then enableBase.Visible = true end
				if enableButton and (enableButton:IsA("TextButton") or enableButton:IsA("ImageButton")) then
					Utility.Preset.SetupButton(enableButton, {
						sound = true,
						hover = true,
						press = true,
						onClick = function()
							self:ToggleSetting("doorbell", true, "toggleDoorbell")
						end
					})
				end
			end
		end
	end

	local paparazziButton = content:FindFirstChild("paparazziButton")
	if paparazziButton then
		local disabledBase = paparazziButton:FindFirstChild("disabledBase")
		local disabledButton = disabledBase and disabledBase:FindFirstChild("disabledButton")
		local paparazziGamePassId, paparazziGamePass, hasPaparazzi = Modules.Market:CheckOwnership("paparazzi", Players.LocalPlayer)

		if hasPaparazzi then
			if disabledBase then disabledBase.Visible = true end
			if disabledButton and (disabledButton:IsA("TextButton") or disabledButton:IsA("ImageButton")) then
				Utility.Preset.SetupButton(disabledButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						self:ToggleSetting("paparazzi", false, "togglePaparazzi")
					end
				})
			end
		else
			if disabledBase then disabledBase.Visible = false end
		end
	end

	local securityCameraButton = content:FindFirstChild("securityCameraButton")
	if securityCameraButton then
		local enableBase = securityCameraButton:FindFirstChild("enableBase")
		local enableButton = enableBase and enableBase:FindFirstChild("enableButton")

		local securityGamePassId, securityGamePass, hasSecurity = Modules.Market:CheckOwnership("security", Players.LocalPlayer)
		if hasSecurity then
			if enableBase then enableBase.Visible = true end
			if enableButton and (enableButton:IsA("TextButton") or enableButton:IsA("ImageButton")) then
				Utility.Preset.SetupButton(enableButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						self:ToggleSetting("securityCameras", false, "toggleSecurityCameras")
					end
				})
			end
		else
			if enableBase then enableBase.Visible = false end
		end
	end
end


--[[ Input Functions ]]
function PhoneController:SetupInput()
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end

		if input.KeyCode == Enum.KeyCode.P then
			self:TogglePhone()
		end
	end)

	if TextChatService then
		TextChatService.SendingMessage:Connect(function(message)
			if State.phone.current_app == "call" then
				Controllers.Event:FireServer("Phone.Chat", { text = message.Text })
			end
		end)
	end

	LocalPlayer.CharacterAdded:Connect(function(character)
		self:ClosePhone()
		self:CloseAvatar()
	end)
end

--[[ Phone Functions ]]
function PhoneController:TogglePhone()
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	local isAvatarEditorOpen = avatarGui and avatarGui.Enabled

	if isAvatarEditorOpen then
		return
	end

	if State.phone.is_open then
		self:ClosePhone()
	else
		self:OpenPhone()
	end
end

function PhoneController:OpenPhone()
	local character = LocalPlayer.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
	end
	if State.phone.transitioning then return end

	if State.hotbar and State.hotbar.toggled then
		for slotNum, isToggled in pairs(State.hotbar.toggled) do
			if isToggled then
				local slotData = State.hotbar.slots[slotNum]
				if slotData then
					local toolName = slotData.toolName
					local toolData = slotData.toolData
					local equipToCharacter = toolData and toolData.Properties and toolData.Properties.EquipToCharacter == true

					if equipToCharacter then
						Controllers.Event:FireServer("Phone.Item", { itemName = toolName, itemData = toolData })
					else
						self:UnequipTool(toolName)
					end
				end

				State.hotbar.toggled[slotNum] = false
				State.hotbar.equipped[slotNum] = false
				self:UpdateHotbar(slotNum, false, false)
			end
		end
	end

	State.phone.transitioning = true
	State.phone.is_open = true
	State.phone.current_app = "home"

	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	local isAvatarEditorOpen = avatarGui and avatarGui.Enabled

	if not isAvatarEditorOpen then
		self:EquipPhone()
	end
	self:HideApps()

	local lockedContainer = State.ui.gui:FindFirstChild("lockedContainer")
	local homeContainer = State.ui.containers.home

	if lockedContainer and State.phone.is_locked then
		local targetPos = State.ui.original_positions["lockedContainer"] or UDim2.new(0.5, 0, 0.5, 0)
		local x = targetPos.X
		lockedContainer.Position = UDim2.new(x.Scale, x.Offset, 1.5, 0)
		lockedContainer.Visible = true

		local closeButton = State.ui.containers.phone and State.ui.containers.phone:FindFirstChild("closeButton")
		if closeButton then closeButton.Visible = true end

		Utility.Controller.To(lockedContainer, {
			Position = targetPos
		}, {
			duration = 0.25,
			easingStyle = Utility.Controller.Easing.Quad,
			easingDirection = Utility.Controller.Easing.Out,
			onComplete = function()
				State.phone.transitioning = false
			end
		})
	elseif homeContainer then
		self:ShowApp("home")
		local targetPos = State.time.original_position
		local x = targetPos.X
		homeContainer.Position = UDim2.new(x.Scale, x.Offset, 1.5, 0)
		homeContainer.Visible = true
		self:StartTime()
		local closeButton = State.ui.containers.phone and State.ui.containers.phone:FindFirstChild("closeButton")
		if closeButton then closeButton.Visible = true end

		Utility.Controller.To(homeContainer, {
			Position = targetPos
		}, {
			duration = 0.25,
			easingStyle = Utility.Controller.Easing.Quad,
			easingDirection = Utility.Controller.Easing.Out,
			onComplete = function()
				State.phone.transitioning = false
			end
		})
	end
end

function PhoneController:EquipPhone()
	if Controllers and Controllers.Event then
		Controllers.Event:FireServer("Phone.Equip", {
			action = "equip"
		})
	end
end

function PhoneController:UnequipPhone()
	local player = Players.LocalPlayer
	if player and Controllers and Controllers.Pose then
		local phoneTool = nil

		if player.Character then
			phoneTool = player.Character:FindFirstChild("Phone")
		end

		if not phoneTool then
			local backpack = player:FindFirstChild("Backpack")
			if backpack then
				phoneTool = backpack:FindFirstChild("Phone")
			end
		end

		if phoneTool and phoneTool:IsA("Tool") then
			Controllers.Pose:StopPose(phoneTool)
		end
	end

	if Controllers and Controllers.Event then
		Controllers.Event:FireServer("Phone.Equip", {
			action = "unequip"
		})
	end
end

function PhoneController:HandlePhone(targetPlayer, action)
	local player = targetPlayer or Players.LocalPlayer
	if not player or not player.Character then return end

	if not Controllers or not Controllers.Pose then return end

	if action == "equip" then
		local phoneTool = player.Character:FindFirstChild("Phone")
		if phoneTool and phoneTool:IsA("Tool") then
			Controllers.Pose:PlayPose(phoneTool, "HOLD")
		end
	elseif action == "unequip" then
		local backpack = player:FindFirstChild("Backpack")
		local phoneTool = player.Character:FindFirstChild("Phone")
		if not phoneTool and backpack then
			phoneTool = backpack:FindFirstChild("Phone")
		end

		if phoneTool and phoneTool:IsA("Tool") then
			Controllers.Pose:StopPose(phoneTool)
		else
			Controllers.Pose:StopAllPoses()
		end
	end
end

function PhoneController:ClosePhone()
	if State.phone.transitioning then return end
	State.phone.transitioning = true
	State.phone.is_open = false
	State.phone.is_locked = true

	if State.phone.current_app == "call" or State.phone.current_app == "receive_call" then
		if State.calls.active and State.calls.active.user_id then
			Controllers.Event:FireServer("Phone.Call", { action = "end" })
			self:HideCall()
		end
	end

	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	local isAvatarEditorOpen = avatarGui and avatarGui.Enabled

	if not isAvatarEditorOpen then
		self:UnequipPhone()

		local player = Players.LocalPlayer
		if player and player.Character and Controllers and Controllers.Pose then
			local backpack = player:FindFirstChild("Backpack")
			local phoneTool = player.Character:FindFirstChild("Phone")
			if not phoneTool and backpack then
				phoneTool = backpack:FindFirstChild("Phone")
			end

			if phoneTool and phoneTool:IsA("Tool") then
				Controllers.Pose:StopPose(phoneTool)
			end
		end
	end

	local closeButton = State.ui.containers.phone and State.ui.containers.phone:FindFirstChild("closeButton")
	if closeButton then closeButton.Visible = false end

	for emoteKey, emoteInfo in pairs(State.phone.emotes_data) do
		if emoteInfo.button then
			emoteInfo.button.Visible = false
		end
	end

	self:CleanupResize()

	local lockedContainer = State.ui.gui:FindFirstChild("lockedContainer")
	local activeContainer
	do
		local currentAppId = State.phone.current_app
		if currentAppId and currentAppId ~= "home" then
			local currentContainerName = PHONE_APPS[currentAppId]
			if currentContainerName then
				local c = State.ui.gui:FindFirstChild(currentContainerName)
				if c and c:IsA("GuiObject") and c.Visible then
					activeContainer = c
				end
			end
		end

		if not activeContainer then
			for _, containerName in pairs(PHONE_APPS) do
				local c = State.ui.gui:FindFirstChild(containerName)
				if c and c:IsA("GuiObject") and c.Visible and containerName ~= "homeContainer" then
					activeContainer = c
					break
				end
			end
		end

		if not activeContainer then
			activeContainer = State.ui.containers.home
		end
	end

	if lockedContainer and lockedContainer.Visible then
		local x = lockedContainer.Position.X
		Utility.Controller.To(lockedContainer, {
			Position = UDim2.new(x.Scale, x.Offset, 1.5, 0)
		}, {
			duration = 0.25,
			easingStyle = Utility.Controller.Easing.Quad,
			easingDirection = Utility.Controller.Easing.In,
			onComplete = function()
				self:HideApps()
				self:StopTime()
				local orig = State.ui.original_positions["lockedContainer"]
				if orig then
					lockedContainer.Position = orig
				end
				lockedContainer.Visible = false
				State.phone.transitioning = false
			end
		})
	elseif activeContainer and activeContainer:IsA("GuiObject") then
		local visibleContainers = {}

		for _, containerName in pairs(PHONE_APPS) do
			local container = State.ui.gui:FindFirstChild(containerName)
			if container and container:IsA("GuiObject") and container.Visible then
				table.insert(visibleContainers, container)
			end
		end

		local completedCount = 0
		local totalContainers = #visibleContainers

		for _, container in pairs(visibleContainers) do
			local x = container.Position.X
			local originalSize = container.Size
			local originalPosition = container.Position

			Utility.Controller.To(container, {
				Position = UDim2.new(x.Scale, x.Offset, 1.5, 0)
			}, {
				duration = 0.25,
				easingStyle = Utility.Controller.Easing.Quad,
				easingDirection = Utility.Controller.Easing.In,
				onComplete = function()
					container.Visible = false
					container.Position = originalPosition
					container.Size = originalSize

					completedCount = completedCount + 1
					if completedCount >= totalContainers then
						self:StopTime()
						State.phone.current_app = "home"
						State.phone.transitioning = false

						local homeContainer = State.ui.containers.home
						if homeContainer and State.ui.original_sizes and State.ui.original_sizes["homeContainer"] then
							homeContainer.Size = State.ui.original_sizes["homeContainer"]
						end
						if homeContainer and State.ui.original_rotations and State.ui.original_rotations["homeContainer"] then
							homeContainer.Rotation = State.ui.original_rotations["homeContainer"]
						end
					end
				end
			})
		end
	else
		self:HideApps()
		self:StopTime()
		if State.ui.containers.home then State.ui.containers.home.Visible = false end
		State.phone.current_app = "home"
		State.phone.transitioning = false
	end

	State.phone.transitioning = false
end

function PhoneController:OpenApp(appId)
	local currentTime = tick()
	if currentTime - State.phone.app_debounce < 0.2 then
		return
	end
	State.phone.app_debounce = currentTime

	self:CancelTweens()

	if not State.phone.is_open then
		self:OpenPhone()
		task.wait(0.1)
	end

	if State.phone.transitioning then
		task.wait(0.1)
	end

	State.phone.app_opening = true
	State.phone.current_app = appId
	State.phone.open_apps[appId] = true

	self:PressButton(appId)
	self:ShowApp(appId)

	local action = APP_ACTIONS[appId]
	if action then
		action(self)
	end

	Controllers.Event:FireServer("Phone.Toggle", {
		appId = appId
	})
end

function PhoneController:CloseApp(appId)
	State.phone.open_apps[appId] = nil

	if State.phone.current_app == appId then
		self:GoHome(appId == "shop")
	end

	self:HideApp(appId)

	Controllers.Event:FireServer("Phone.Toggle", {
		appId = appId
	})
end

function PhoneController:GoHome(skipCancelTweens)
	local currentTime = tick()
	if currentTime - State.phone.app_debounce < 0.2 then
		return
	end
	State.phone.app_debounce = currentTime

	if not skipCancelTweens then
		self:CancelTweens()
	end

	State.phone.current_app = "home"

	local homeContainer = State.ui.containers.home
	if homeContainer then
		homeContainer.Visible = true
		homeContainer.ZIndex = 1
	end

	self:HideApps("home")
end

function PhoneController:ShowApp(appId)
	local containerName = PHONE_APPS[appId]
	if containerName then
		local container = State.ui.gui:FindFirstChild(containerName)
		if container then
			if container:IsA("GuiObject") then
				local orig = State.ui.original_positions[containerName]
				local origSize = State.ui.original_positions[containerName .. "Size"]

				if NO_ANIMATION and NO_ANIMATION[appId] then
					container.Visible = true
					container.ZIndex = 2
					self:HideApps(appId)
					self:ReleaseButton(appId)
					State.phone.app_opening = false
				elseif orig and origSize then
					local originalSize = origSize
					local originalPosition = orig

					container.Size = originalSize
					container.Position = UDim2.new(originalPosition.X.Scale, originalPosition.X.Offset, 1.5, 0)
					container.ZIndex = 2
					container.Visible = true

					local tween = Utility.Controller.To(container, {
						Position = originalPosition
					}, {
						duration = 0.25,
						easingStyle = Utility.Controller.Easing.Quad,
						easingDirection = Utility.Controller.Easing.Out,
						onComplete = function()
							self:HideApps(appId)
							self:ReleaseButton(appId)
							State.phone.app_opening = false
						end
					})

					table.insert(State.phone.active_tweens, tween)
				else
					container.Visible = true
					self:HideApps(appId)
					self:ReleaseButton(appId)
					State.phone.app_opening = false
				end
			else
				container.Visible = true
				self:HideApps(appId)
				self:ReleaseButton(appId)
				State.phone.app_opening = false
			end
		else
			self:ReleaseButton(appId)
			State.phone.app_opening = false
			State.phone.current_app = "home"
		end
	else
		self:ReleaseButton(appId)
		State.phone.app_opening = false
		State.phone.current_app = "home"
	end
end

function PhoneController:HideApp(appId)
	local containerName = PHONE_APPS[appId]
	if containerName then
		local container = State.ui.gui:FindFirstChild(containerName)
		if container then
			container.Visible = false
		end
	end
end

function PhoneController:CancelTweens()
	for _, tween in pairs(State.phone.active_tweens) do
		if tween and tween.Cancel then
			pcall(function()
				tween:Cancel()
			end)
		end
	end
	State.phone.active_tweens = {}
end

function PhoneController:PressButton(appId)
	local homeContainer = State.ui.containers.home
	if homeContainer then
		local appButton = homeContainer:FindFirstChild(appId .. "App")
		if appButton then
			local base = appButton:FindFirstChild("base")
			local targetElement = base or appButton

			if targetElement then
				Utility.Controller.To(targetElement, {
					Size = UDim2.new(0.9, 0, 0.9, 0)
				}, {
					duration = 0.1,
					easingStyle = Utility.Controller.Easing.Exponential,
					easingDirection = Utility.Controller.Easing.Out
				})
			end
		end
	end
end

function PhoneController:ReleaseButton(appId)
	local homeContainer = State.ui.containers.home
	if homeContainer then
		local appButton = homeContainer:FindFirstChild(appId .. "App")
		if appButton then
			local base = appButton:FindFirstChild("base")
			local targetElement = base or appButton

			if targetElement then
				Utility.Controller.To(targetElement, {
					Size = UDim2.new(1, 0, 1, 0)
				}, {
					duration = 0.2,
					easingStyle = Utility.Controller.Easing.Back,
					easingDirection = Utility.Controller.Easing.Out
				})
			end
		end
	end
end

function PhoneController:HideApps(excludeAppId)
	local excludeContainerName = excludeAppId and PHONE_APPS[excludeAppId]

	for appId, containerName in pairs(PHONE_APPS) do
		if not excludeAppId or (appId ~= excludeAppId and appId ~= "home") then
			local container = State.ui.gui:FindFirstChild(containerName)
			if container and container.Visible then
				if excludeContainerName and containerName == excludeContainerName then
				else
					if container:IsA("GuiObject") then
						local orig = State.ui.original_positions[containerName]
						if orig then
							local originalSize = container.Size
							local originalPosition = container.Position
							local x = originalPosition.X
							local tween = Utility.Controller.To(container, {
								Position = UDim2.new(x.Scale, x.Offset, 1.5, 0)
							}, {
								duration = 0.2,
								easingStyle = Utility.Controller.Easing.Quad,
								easingDirection = Utility.Controller.Easing.In,
								onComplete = function()
									container.Visible = false
									container.Position = originalPosition
									container.Size = originalSize
								end
							})
							table.insert(State.phone.active_tweens, tween)
						else
							container.Visible = false
						end
					else
						container.Visible = false
					end
				end
			end
		end
	end

	if not excludeAppId or excludeAppId ~= "houseControls" then
		self:HideHouseControls()
	end
end

--[[ Data Functions ]]
function PhoneController:InitializeData(data)
	if data.apps then
		State.data.apps = data.apps
	end

	if data.settings then
		State.data.settings = data.settings
	end

	if data.profile then
		State.data.profile = data.profile

		if type(data.profile.roleplayName) == "string" then
			Players.LocalPlayer:SetAttribute("NAME", data.profile.roleplayName)
		end
		if type(data.profile.roleplayBio) == "string" then
			Players.LocalPlayer:SetAttribute("BIO", data.profile.roleplayBio)
		end
	end

	if data.phone then
		State.data.phone = data.phone
	end

	if data.inventory then
		State.inventory = data.inventory
	else
		State.inventory = {}
	end

	self:ApplyDefaults()

	if State.data.phone and State.data.phone.currentWallpaper then
		self:ApplyWallpaper(State.data.phone.currentWallpaper)
	end

	local settingsContainer = State.ui.gui and State.ui.gui:FindFirstChild("settingsContainer")
	if settingsContainer then
		self:UpdateGui(settingsContainer)
	end
end

function PhoneController:ApplyDefaults()
	local phoneData = State.data.phone or {}
	if not phoneData.currentWallpaper then
		phoneData.currentWallpaper = "pink"
		State.data.phone = phoneData
		self:ApplyWallpaper("pink")
	end

	local settings = State.data.settings or {}
	if settings.notifications == nil then settings.notifications = true end
	if settings.calls == nil then settings.calls = true end
	if settings.doorbell == nil then settings.doorbell = true end
	if settings.paparazzi == nil then settings.paparazzi = false end
	if settings.securityCameras == nil then settings.securityCameras = false end
	State.data.settings = settings
end

function PhoneController:ReceiveNotification(notification)
	local settings = State.data.settings or {}

	local shouldShow = true
	if notification.appId == "messages" then
		shouldShow = settings.notifications ~= false
	elseif notification.appId == "phone" then
		shouldShow = settings.calls ~= false
	elseif notification.appId == "doorbell" then
		shouldShow = settings.doorbell ~= false
	elseif notification.appId == "paparazzi" then
		shouldShow = settings.paparazzi ~= false
	elseif notification.appId == "securityCameras" then
		shouldShow = settings.securityCameras ~= false
	end

	if not shouldShow then
		return
	end

	local currentTime = tick()
	local notificationKey = notification.title .. "|" .. notification.message .. "|" .. (notification.appId or "")
	local cooldownTime = 10

	if State.notifications.lastNotification == notificationKey then
		local timeSinceLast = currentTime - State.notifications.lastNotificationTime
		if timeSinceLast < cooldownTime then
			return
		end
	end

	State.notifications.lastNotification = notificationKey
	State.notifications.lastNotificationTime = currentTime

	table.insert(State.data.notifications, notification)
	table.insert(State.notifications.queue, notification)
	self:ProcessNotifications()
end

function PhoneController:ProcessNotifications()
	if State.notifications.showing or #State.notifications.queue == 0 then
		return
	end

	if not State.phone.is_open or State.phone.is_locked then
		return
	end

	State.notifications.showing = true
	local notification = table.remove(State.notifications.queue, 1)
	State.notifications.notification = notification

	self:ShowNotification(notification)
end

function PhoneController:ShowNotification(notification)
	if not State.phone.is_open or State.phone.is_locked then
		State.notifications.showing = false
		State.notifications.notification = nil
		return
	end

	local bannerContainer = State.ui.gui:FindFirstChild("notificationBannerContainer")
	if bannerContainer then
		local banner = bannerContainer:FindFirstChild("notificationBanner")
		if banner then
			local playerText = banner:FindFirstChild("playerText")
			local messageText = banner:FindFirstChild("messageText")
			local isCallingText = banner:FindFirstChild("isCallingText")
			local profileImage = banner:FindFirstChild("profileImage") or banner:FindFirstChild("contactIcon")

			if playerText then
				if notification.isParty then
					playerText.Text = notification.fromName or "Party Invite"
				else
					playerText.Text = notification.title or "Notification"
				end
			end

			if messageText then
				if notification.isParty then
					messageText.Text = "Tap to join the party!"
				else
					messageText.Text = notification.message or ""
				end
			end

			if profileImage and profileImage:IsA("ImageLabel") then
				if notification.isCall or notification.isParty or (notification.fromUserId and notification.appId == "messages") then
					local success, thumbnailUrl = pcall(function()
						return Players:GetUserThumbnailAsync(notification.fromUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
					end)
					if success then
						profileImage.Image = thumbnailUrl
					end
				else
					local appId = notification.appId or "settings"
					local iconId = APP_ICONS[appId] or APP_ICONS.settings
					profileImage.Image = "rbxassetid://" .. iconId
				end
			end

			if isCallingText then
				if notification.isCall or notification.isParty then
					isCallingText.Visible = true
				else
					isCallingText.Visible = false
				end
			end

			if notification.fromUserId and notification.fromName then
				local connection
				connection = banner.MouseButton1Click:Connect(function()
					if connection then
						connection:Disconnect()
					end
					if notification.isCall then
						self:RecieveCall(notification.fromUserId, notification.fromName)
					elseif notification.isParty then
						Controllers.Event:FireServer("House.Party", {
							action = "accept",
							hostUserId = notification.fromUserId
						})
					else
						self:OpenThread(notification.fromUserId, notification.fromName)
					end
				end)
			end

			local originalPosition = State.ui.original_positions["notificationBanner"] or banner.Position
			local startPosition = UDim2.new(
				originalPosition.X.Scale,
				originalPosition.X.Offset,
				originalPosition.Y.Scale - 0.2,
				originalPosition.Y.Offset
			)

			bannerContainer.Visible = true
			bannerContainer.ZIndex = 1000
			banner.Visible = true
			banner.Position = startPosition

			Utility.Controller.Tween(banner, {
				Position = originalPosition
			}, {
				Duration = 0.5,
				EasingStyle = Enum.EasingStyle.Bounce,
				EasingDirection = Enum.EasingDirection.Out
			})

			task.wait(3)

			Utility.Controller.Tween(banner, {
				Position = startPosition
			}, {
				Duration = 0.3,
				EasingStyle = Enum.EasingStyle.Quad,
				EasingDirection = Enum.EasingDirection.In
			})

			task.wait(0.3)
			banner.Position = originalPosition
			banner.Visible = false

			State.notifications.showing = false
			State.notifications.notification = nil

			self:ProcessNotifications()
		end
	end
end

function PhoneController:ShowBubble(text)
	local success, result = pcall(function()
		local player = game.Players.LocalPlayer
		if player and player.Character then
			return TextChatService:DisplayBubble(player.Character, text)
		else
			return nil
		end
	end)

	if success and result then
		task.delay(3, function()
			if result then
				result:Destroy()
			end
		end)
	end
end

function PhoneController:StartTime()
	if not State.time then return end

	local function UpdateTime()
		local Lighting = game:GetService("Lighting")
		local clockTime = Lighting.ClockTime

		local hour = math.floor(clockTime)
		local minute = math.floor((clockTime - hour) * 60)

		local period = hour >= 12 and "PM" or "AM"
		local displayHour = hour == 0 and 12 or (hour > 12 and hour - 12 or hour)

		local timeString = string.format("%d:%02d %s", displayHour, minute, period)

		if State.time.label then
			State.time.label.Text = timeString
		end

		if State.time.lockedTimeLabel then
			State.time.lockedTimeLabel.Text = timeString
		end

		if State.time.lockedDayLabel then
			local dayNames = {
				monday = "Monday",
				tuesday = "Tuesday",
				wednesday = "Wednesday",
				thursday = "Thursday",
				friday = "Friday",
				saturday = "Saturday",
				sunday = "Sunday"
			}

			local currentDay = State.time.currentDayOfWeek or "monday"
			local displayDay = dayNames[currentDay] or "Monday"
			State.time.lockedDayLabel.Text = displayDay
		end
	end

	UpdateTime()
	State.time.connection = game:GetService("RunService").Heartbeat:Connect(UpdateTime)
end

function PhoneController:StopTime()
	if State.time and State.time.connection then
		State.time.connection:Disconnect()
		State.time.connection = nil
	end
end

--[[ Weather Functions ]]
function PhoneController:RequestWeather()
	Controllers.Event:FireServer("Weather.Request", {})
end

function PhoneController:UpdateWeather(container)
	if not container then return end

	local weatherData = State.weather.data
	if not weatherData then return end

	local main = container:FindFirstChild("main")
	if not main then return end

	local currentWeather = weatherData.current
	local forecast = weatherData.forecast

	if currentWeather then
		local degreeText = main:FindFirstChild("degreeText")
		if degreeText then
			degreeText.Text = currentWeather.temperature .. "°F"

			local weatherIcon = degreeText:FindFirstChild("weatherIcon")
			if weatherIcon then
				State.weather.icons.weather = weatherIcon
				if currentWeather.icon then
					weatherIcon.Image = currentWeather.icon
				end
			end
		end

		local weatherText = main:FindFirstChild("weatherText")
		if weatherText then
			weatherText.Text = currentWeather.name
		end

		if State.weather.icons.locked and currentWeather.icon then
			State.weather.icons.locked.Image = currentWeather.icon
		end

		local weatherDetails = main:FindFirstChild("weatherDetails")
		if weatherDetails then
			local wind = weatherDetails:FindFirstChild("wind")
			if wind then
				local valueText = wind:FindFirstChild("valueText")
				if valueText then
					valueText.Text = currentWeather.wind .. " mph"
				end
			end

			local humidity = weatherDetails:FindFirstChild("humidity")
			if humidity then
				local valueText = humidity:FindFirstChild("valueText")
				if valueText then
					valueText.Text = currentWeather.humidity .. "%"
				end
			end

			local visibility = weatherDetails:FindFirstChild("visbility")
			if visibility then
				local valueText = visibility:FindFirstChild("valueText")
				if valueText then
					valueText.Text = currentWeather.visibility .. " mi"
				end
			end
		end
	end

	if forecast then
		local forecastDetails = main:FindFirstChild("forecastDetails")
		if forecastDetails then
			for i = 1, 3 do
				local dayFrame = forecastDetails:FindFirstChild("day" .. i)
				if dayFrame and forecast[i] then
					local dayData = forecast[i]

					local dayText = dayFrame:FindFirstChild("dayText")
					if dayText then
						dayText.Text = dayData.day
					end

					local tempText = dayFrame:FindFirstChild("tempText")
					if tempText then
						tempText.Text = dayData.lowTemp .. "°"
					end

					local weatherIcon = dayFrame:FindFirstChild("weatherIcon")
					if weatherIcon and dayData.icon then
						weatherIcon.Image = dayData.icon
					end
				end
			end
		end
	end
end

--[[ Call Functions ]]
function PhoneController:PopulateCalls(container)
	if not container then return end

	local contactsButton = container:FindFirstChild("contactsButton")
	if contactsButton then
		contactsButton.Visible = true
	end

	local top = container:FindFirstChild("top")
	if top then
		local callsText = top:FindFirstChild("callsText")
		if callsText and callsText:IsA("TextLabel") then
			callsText.Text = "Calls List"
		end
	end

	local content = container:FindFirstChild("container")
	if not content then return end

	local template
	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("TextButton") and child.Name == "contactButton" then
			template = child
			break
		end
	end

	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("TextButton") and child.Name == "contactButton" and child ~= template then
			child:Destroy()
		end
	end

	if not template then return end
	template.Visible = false

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer or game:GetService("RunService"):IsStudio() then
			local button = template:Clone()
			button.Parent = content
			button.Visible = true
			button:SetAttribute("TargetUserId", player.UserId)
			local playerText = button:FindFirstChild("playerText")
			if playerText and playerText:IsA("TextLabel") then
				playerText.Text = player:GetAttribute("NAME") or player.DisplayName or player.Name
			end

			local profileImage = button:FindFirstChild("profileImage") or button:FindFirstChild("contactIcon")
			if profileImage and profileImage:IsA("ImageLabel") then
				local success, thumbnailUrl = pcall(function()
					return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
				end)
				if success then
					profileImage.Image = thumbnailUrl
				end
			end

			Utility.Preset.SetupButton(button, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:StartCall(player.UserId, player:GetAttribute("NAME") or player.DisplayName or player.Name)
				end
			})
		end
	end
end

function PhoneController:StartCall(targetUserId, targetName)
	if not targetUserId then return end

	local currentTime = tick()
	if currentTime - State.phone.call_debounce < 2.0 then
		return
	end
	State.phone.call_debounce = currentTime

	if State.calls.active and State.calls.active.user_id then
		return
	end

	State.phone.previous_app = State.phone.current_app

	State.calls.active = {
		user_id = targetUserId,
		display_name = targetName or "Unknown User"
	}

	Controllers.Event:FireServer("Phone.Call", {
		action = "request",
		targetUserId = targetUserId
	})

	task.delay(30, function()
		if State.calls.active and State.calls.active.user_id == targetUserId then
			Controllers.Event:FireServer("Phone.Call", { action = "end" })
		end
	end)
end

function PhoneController:ShowCall(targetUserId, displayName, status)
	if not targetUserId then return end

	State.calls.active = {
		user_id = targetUserId,
		display_name = displayName or "Unknown User"
	}

	local callContainer = State.ui.gui:FindFirstChild("callContainer")
	if callContainer then
		local content = callContainer:FindFirstChild("container")
		if content then
			local contactInformation = content:FindFirstChild("contactInformation")
			if contactInformation then
				local playerText = contactInformation:FindFirstChild("playerText")
				if playerText then
					playerText.Text = displayName
				end

				local profileImage = contactInformation:FindFirstChild("profileImage") or contactInformation:FindFirstChild("contactIcon")
				if profileImage and profileImage:IsA("ImageLabel") then
					local success, thumbnailUrl = pcall(function()
						return Players:GetUserThumbnailAsync(targetUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
					end)
					if success then
						profileImage.Image = thumbnailUrl
					end
				end

				local statusText = contactInformation:FindFirstChild("statusText")
				if statusText and statusText:IsA("TextLabel") then
					statusText.Text = status
				end
			end
		end

		if callContainer:IsA("GuiObject") then
			local orig = State.ui.original_positions["callContainer"]
			local origSize = State.ui.original_positions["callContainerSize"]
			if orig and origSize then
				local originalSize = origSize
				local originalPosition = orig

				callContainer.Size = originalSize
				callContainer.Position = UDim2.new(originalPosition.X.Scale, originalPosition.X.Offset, 1.5, 0)
				callContainer.ZIndex = 4
				callContainer.Visible = true

				local tween = Utility.Controller.To(callContainer, {
					Position = originalPosition
				}, {
					duration = 0.25,
					easingStyle = Utility.Controller.Easing.Quad,
					easingDirection = Utility.Controller.Easing.Out
				})

				table.insert(State.phone.active_tweens, tween)
			else
				callContainer.ZIndex = 4
				callContainer.Visible = true
			end
		else
			callContainer.Visible = true
		end

		State.phone.current_app = "call"
	end
end

function PhoneController:RecieveCall(fromUserId, fromName)
	if not fromUserId then return end

	local currentTime = tick()
	if currentTime - State.phone.incoming_call_debounce < 2.0 then
		return
	end
	State.phone.incoming_call_debounce = currentTime

	if State.calls.active and State.calls.active.user_id then
		return
	end

	State.calls.active = {
		user_id = fromUserId,
		display_name = fromName or "Unknown User"
	}

	local player = Players.LocalPlayer
	if player and player.Character then
		local phoneTool = player.Character:FindFirstChild("Phone")
		if not phoneTool then
			if not State.phone.is_open then
				self:OpenPhone()
			end
		end
	end

	if State.phone.is_locked then
		self:UnlockPhone()
	end

	local receiveCallContainer = State.ui.gui:FindFirstChild("receiveCallContainer")
	if receiveCallContainer then
		local content = receiveCallContainer:FindFirstChild("container")
		if content then
			local contactInformation = content:FindFirstChild("contactInformation")
			if contactInformation then
				local playerText = contactInformation:FindFirstChild("playerText")
				if playerText then
					playerText.Text = fromName
				end

				local profileImage = contactInformation:FindFirstChild("profileImage") or contactInformation:FindFirstChild("contactIcon")
				if profileImage and profileImage:IsA("ImageLabel") then
					local success, thumbnailUrl = pcall(function()
						return Players:GetUserThumbnailAsync(fromUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
					end)
					if success then
						profileImage.Image = thumbnailUrl
					end
				end

				local statusText = contactInformation:FindFirstChild("statusText")
				if statusText and statusText:IsA("TextLabel") then
					self:StartRinging(statusText)
				end
			end
		end

		if receiveCallContainer:IsA("GuiObject") then
			local orig = State.ui.original_positions["receiveCallContainer"]
			if orig then
				local originalSize = receiveCallContainer.Size
				local originalPosition = receiveCallContainer.Position

				receiveCallContainer.Size = originalSize
				receiveCallContainer.Position = UDim2.new(originalPosition.X.Scale, originalPosition.X.Offset, 1.5, 0)
				receiveCallContainer.ZIndex = 5
				receiveCallContainer.Visible = true

				local tween = Utility.Controller.To(receiveCallContainer, {
					Position = originalPosition
				}, {
					duration = 0.25,
					easingStyle = Utility.Controller.Easing.Quad,
					easingDirection = Utility.Controller.Easing.Out,
					onComplete = function()
						local callContainer = State.ui.gui:FindFirstChild("callContainer")
						if callContainer then
							local content = callContainer:FindFirstChild("container")
							if content then
								local contactInformation = content:FindFirstChild("contactInformation")
								if contactInformation then
									local playerText = contactInformation:FindFirstChild("playerText")
									if playerText then
										playerText.Text = fromName
									end

									local profileImage = contactInformation:FindFirstChild("profileImage") or contactInformation:FindFirstChild("contactIcon")
									if profileImage and profileImage:IsA("ImageLabel") then
										local success, thumbnailUrl = pcall(function()
											return Players:GetUserThumbnailAsync(fromUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
										end)
										if success then
											profileImage.Image = thumbnailUrl
										end
									end

									local statusText = contactInformation:FindFirstChild("statusText")
									if statusText and statusText:IsA("TextLabel") then
										statusText.Text = "00:00"
									end
								end
							end

							if callContainer:IsA("GuiObject") then
								local orig = State.ui.original_positions["callContainer"]
								local origSize = State.ui.original_positions["callContainerSize"]
								if orig then
									callContainer.Position = orig
								end
								if origSize then
									callContainer.Size = origSize
								end
							end
							callContainer.Visible = true
						end
					end
				})

				table.insert(State.phone.active_tweens, tween)
			else
				receiveCallContainer.Visible = true
			end
		else
			receiveCallContainer.Visible = true
		end

		State.phone.current_app = "receive_call"
	end
end

function PhoneController:HideCall()
	self:StopTimer()
	self:StopRinging()

	local callContainer = State.ui.gui:FindFirstChild("callContainer")
	if callContainer then
		callContainer.Visible = false
	end

	local receiveCallContainer = State.ui.gui:FindFirstChild("receiveCallContainer")
	if receiveCallContainer then
		receiveCallContainer.Visible = false
	end

	State.calls.active = {
		user_id = nil,
		display_name = nil
	}
end

function PhoneController:StartTimer(targetUserId, displayName)
	if not targetUserId then return end

	State.calls.active = {
		user_id = targetUserId,
		display_name = displayName or "Unknown User"
	}

	State.calls.timer.start_time = tick()

	local receiveCallContainer = State.ui.gui:FindFirstChild("receiveCallContainer")
	if receiveCallContainer then
		receiveCallContainer.Visible = false
	end

	State.phone.current_app = "call"
	self:UpdateTimer()
end

function PhoneController:UpdateTimer()
	if State.calls.timer.connection then
		State.calls.timer.connection:Disconnect()
	end

	State.calls.timer.connection = game:GetService("RunService").Heartbeat:Connect(function()
		if not State.calls.timer.start_time then return end

		local elapsed = tick() - State.calls.timer.start_time
		local minutes = math.floor(elapsed / 60)
		local seconds = math.floor(elapsed % 60)
		local timeString = string.format("%02d:%02d", minutes, seconds)

		local callContainer = State.ui.gui:FindFirstChild("callContainer")
		if callContainer then
			local content = callContainer:FindFirstChild("container")
			if content then
				local contactInformation = content:FindFirstChild("contactInformation")
				if contactInformation then
					local statusText = contactInformation:FindFirstChild("statusText")
					if statusText and statusText:IsA("TextLabel") then
						statusText.Text = timeString
					end
				end
			end
		end
	end)
end

function PhoneController:StopTimer()
	if State.calls.timer.connection then
		State.calls.timer.connection:Disconnect()
		State.calls.timer.connection = nil
	end
	State.calls.timer.start_time = nil
end

function PhoneController:StartRinging(statusText)
	if not statusText then return end

	local dots = 0
	local lastUpdate = 0
	local connection

	connection = game:GetService("RunService").Heartbeat:Connect(function()
		local currentTime = tick()
		if currentTime - lastUpdate >= 0.5 then
			dots = (dots + 1) % 4
			local dotString = string.rep(".", dots)
			statusText.Text = "Ringing" .. dotString
			lastUpdate = currentTime
		end
	end)

	State.phone.ringing_connection = connection
end

function PhoneController:StopRinging()
	if State.phone.ringing_connection then
		State.phone.ringing_connection:Disconnect()
		State.phone.ringing_connection = nil
	end
end

function PhoneController:StartRingtone()
	if State.phone.ringtone_sound then
		self:StopRingtone()
	end

	State.phone.ringtone_sound = Utility.Sound.Play("UI.CALL_RINGTONE", nil, {
		loop = true,
		volume = 0.5
	})
end

function PhoneController:StopRingtone()
	if State.phone.ringtone_sound then
		Utility.Sound.Stop(State.phone.ringtone_sound)
		State.phone.ringtone_sound = nil
	end
end

function PhoneController:AnchorCharacter(anchored)
	local character = LocalPlayer.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid and humanoid.SeatPart then
		return
	end

	if humanoid then
		if anchored then
			humanoid.WalkSpeed = 0
			humanoid.JumpPower = 0
		else
			humanoid.WalkSpeed = 16
			humanoid.JumpPower = 50
		end
	end
end

--[[ Message Functions ]]
function PhoneController:PopulateMessages(container, searchTerm)
	if not container then return end

	local content = container:FindFirstChild("container")
	if not content then return end

	local template
	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("TextButton") and child.Name == "playerButton" then
			template = child
			break
		end
	end

	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("TextButton") and child.Name == "playerButton" and child ~= template then
			child:Destroy()
		end
	end

	if not template then return end
	template.Visible = false

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer or game:GetService("RunService"):IsStudio() then
			local playerName = player:GetAttribute("NAME") or player.DisplayName or player.Name
			local playerNameLower = string.lower(playerName)

			local shouldShow = true
			if searchTerm and searchTerm ~= "" then
				local searchLower = string.lower(searchTerm)
				shouldShow = string.find(playerNameLower, searchLower, 1, true) ~= nil
			end

			if shouldShow then
				local button = template:Clone()
				button.Parent = content
				button.Visible = true

				local playerText = button:FindFirstChild("playerText")
				if playerText and playerText:IsA("TextLabel") then
					playerText.Text = playerName
				end

				local profileImage = button:FindFirstChild("profileImage") or button:FindFirstChild("contactIcon")
				if profileImage and profileImage:IsA("ImageLabel") then
					local success, thumbnailUrl = pcall(function()
						return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
					end)
					if success then
						profileImage.Image = thumbnailUrl
					end
				end

				local messageText = button:FindFirstChild("messageText")
				local timeText = button:FindFirstChild("timeText")
				local preview = ""
				local ts = 0
				local threadId = tostring(math.min(LocalPlayer.UserId, player.UserId)) .. "-" .. tostring(math.max(LocalPlayer.UserId, player.UserId))
				local messages = State.messages.threads[threadId] or {}
				if messages and #messages > 0 then
					local last = messages[#messages]
					preview = last.text or ""
					ts = last.timestamp or 0
				end
				if messageText and messageText:IsA("TextLabel") then
					messageText.Text = preview
				end
				if timeText and timeText:IsA("TextLabel") then
					if ts > 0 then
						local diff = os.time() - ts
						if diff < 60 then
							timeText.Text = "Now"
						elseif diff < 3600 then
							timeText.Text = tostring(math.floor(diff/60)) .. "m"
						elseif diff < 86400 then
							timeText.Text = tostring(math.floor(diff/3600)) .. "h"
						else
							timeText.Text = tostring(math.floor(diff/86400)) .. "d"
						end
					else
						timeText.Text = ""
					end
				end
				button.MouseButton1Click:Connect(function()
					Utility.Sound.Play("UI.MOUSE_CLICK")
					self:OpenThread(player.UserId, playerName)
				end)
			end
		end
	end
end

function PhoneController:OpenThread(targetUserId, displayName)
	if not targetUserId then return end

	local threadId = tostring(math.min(LocalPlayer.UserId, targetUserId)) .. "-" .. tostring(math.max(LocalPlayer.UserId, targetUserId))

	State.messages.current = {
		user_id = targetUserId,
		thread_id = threadId
	}

	if targetUserId == LocalPlayer.UserId and game:GetService("RunService"):IsStudio() then
		if not State.messages.threads[threadId] then
			State.messages.threads[threadId] = {}
		end
	else
		Controllers.Event:FireServer("Phone.Message", {
			action = "requestThread",
			targetUserId = targetUserId
		})
	end

	self:OpenApp("message_thread")

	local messageThreadContainer = State.ui.gui:FindFirstChild("messageThreadContainer")
	if messageThreadContainer then
		local playerButton = messageThreadContainer:FindFirstChild("playerButton")

		if playerButton then
			local playerText = playerButton:FindFirstChild("playerText")
			if playerText then
				playerText.Text = displayName
			end

			local profileImage = playerButton:FindFirstChild("profileImage") or playerButton:FindFirstChild("contactIcon")
			if profileImage and profileImage:IsA("ImageLabel") then
				local success, thumbnailUrl = pcall(function()
					return Players:GetUserThumbnailAsync(targetUserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
				end)
				if success then
					profileImage.Image = thumbnailUrl
				end
			end

			local arrowIcon = playerButton:FindFirstChild("arrowIcon")
			playerButton.MouseButton1Click:Connect(function()
				local currentTime = tick()
				if currentTime - (State.phone.app_debounce or 0) < 0.5 then
					return
				end
				State.phone.app_debounce = currentTime

				Utility.Sound.Play("UI.MOUSE_CLICK")

				State.phone.current_app = "message"
				local messagesContainer = State.ui.containers.messages
				local messageThreadContainer = State.ui.gui:FindFirstChild("messageThreadContainer")

				if messagesContainer then
					messagesContainer.Visible = true
					messagesContainer.ZIndex = 2
				end

				if messageThreadContainer then
					messageThreadContainer.Visible = false
				end

				self:PopulateMessages(messagesContainer)
			end)
		end

		local content = messageThreadContainer:FindFirstChild("container")
		if content then
			for _, child in ipairs(content:GetChildren()) do
				if child:IsA("Frame") and (child.Name == "sendMessageBubble" or child.Name == "recieveMessageBubble") then
					child.Visible = false
				end
			end
		end

		local messageBar = messageThreadContainer:FindFirstChild("messageBar")
		if messageBar and messageBar:IsA("TextBox") then
			messageBar.Text = ""
		end

		if State.messages.threads[threadId] then
			self:RenderThread(State.messages.threads[threadId])
		end

		self:SetupThreads(messageThreadContainer)
	end
end

function PhoneController:ClearThread(threadId)
	local messageThreadContainer = State.ui.gui:FindFirstChild("messageThreadContainer")
	if not messageThreadContainer then return end

	local content = messageThreadContainer:FindFirstChild("container")
	if not content then return end

	for _, child in ipairs(content:GetChildren()) do
		if child:IsA("Frame") and child.Name == "messageBubble" then
			child:Destroy()
		end
	end

	self:CleanupResize()
end

function PhoneController:CleanupResize()
	if State.phone.resize_connections then
		for _, connection in pairs(State.phone.resize_connections) do
			if connection and typeof(connection) == "RBXScriptConnection" then
				pcall(function()
					connection:Disconnect()
				end)
			end
		end
		State.phone.resize_connections = {}
	end
end

function PhoneController:ReceiveMessage(message)
	local threadId = message.threadId
	if not State.messages.threads[threadId] then
		State.messages.threads[threadId] = {}
	end

	table.insert(State.messages.threads[threadId], message)

	if State.phone.current_app == "message_thread" and State.messages.current.thread_id == threadId then
		self:AddMessage(message)
	elseif message.fromUserId ~= LocalPlayer.UserId then
		self:NotifyMessage(message)
	end
end

function PhoneController:AddMessage(message)
	local messageThreadContainer = State.ui.gui:FindFirstChild("messageThreadContainer")
	if not messageThreadContainer then return end

	local content = messageThreadContainer:FindFirstChild("container")
	if not content then return end

	local isOwn = message.fromUserId == LocalPlayer.UserId and not message.isReceived
	local bubble = self:CreateMessage(message.text or "", isOwn, content)
	bubble.Name = "messageBubble"
	bubble.Visible = false

	task.wait()

	local listLayout = content:FindFirstChild("UIListLayout")

	local containerHeight = content.AbsoluteSize.Y
	local existingHeight = 0
	for _, child in ipairs(content:GetChildren()) do
		if child.Name == "messageBubble" and child ~= bubble and child:IsA("GuiObject") then
			existingHeight = existingHeight + child.AbsoluteSize.Y + 2
		end
	end

	local bubbleIsOwn = bubble.AnchorPoint.X == 1
	if bubbleIsOwn then
		bubble.Position = UDim2.new(1, -8, 0, existingHeight)
	else
		bubble.Position = UDim2.new(0, 8, 0, existingHeight)
	end

	task.wait()

	local newTotalHeight = existingHeight + bubble.AbsoluteSize.Y + 2
	local minHeight = content.AbsoluteSize.Y

	content.CanvasSize = UDim2.new(0, content.AbsoluteSize.X, 0, math.max(newTotalHeight, minHeight))
	content.CanvasPosition = Vector2.new(0, newTotalHeight)

	bubble.Visible = true
end

function PhoneController:NotifyMessage(message)
	if not State.phone.is_open then
		return
	end

	local fromUserId = message.fromUserId
	local fromName = message.fromName

	if not fromName or fromName == "" then
		for _, player in ipairs(Players:GetPlayers()) do
			if player.UserId == fromUserId then
				fromName = player:GetAttribute("NAME") or player.DisplayName or player.Name
				break
			end
		end
	end

	if not fromName or fromName == "" then
		fromName = "Unknown User"
	end

	local notification = {
		title = fromName,
		message = message.text,
		fromUserId = fromUserId,
		fromName = fromName,
		appId = "messages"
	}

	Utility.Sound.Play("UI.MESSAGE_RECEIVE")
	self:ReceiveNotification(notification)

	local bannerContainer = State.ui.gui:FindFirstChild("notificationBannerContainer")
	if bannerContainer then
		local banner = bannerContainer:FindFirstChild("notificationBanner")
		if banner then
			banner.MouseButton1Click:Connect(function()
				self:OpenThread(fromUserId, fromName)
			end)
		end
	end
end

function PhoneController:RenderThread(messages)
	local messageThreadContainer = State.ui.gui:FindFirstChild("messageThreadContainer")
	if not messageThreadContainer then return end

	local content = messageThreadContainer:FindFirstChild("container")
	if not content then
		return
	end

	self:ClearThread(State.messages.current.thread_id)

	local totalHeight = 0
	local messageHeights = {}
	for i, msg in ipairs(messages) do
		local isOwn = msg.fromUserId == LocalPlayer.UserId and not msg.isReceived
		local bubble = self:CreateMessage(msg.text or "", isOwn, content)
		bubble.Name = "messageBubble"
		bubble.Visible = true
		messageHeights[i] = bubble.AbsoluteSize.Y
		totalHeight = totalHeight + bubble.AbsoluteSize.Y + 2
	end

	local containerHeight = content.AbsoluteSize.Y
	local currentY = math.max(totalHeight, containerHeight) - totalHeight
	local messageIndex = 1
	for _, bubble in ipairs(content:GetChildren()) do
		if bubble.Name == "messageBubble" then
			local isOwn = bubble.AnchorPoint.X == 1
			if isOwn then
				bubble.Position = UDim2.new(1, -8, 0, currentY)
			else
				bubble.Position = UDim2.new(0, 8, 0, currentY)
			end
			currentY = currentY + messageHeights[messageIndex] + 2
			messageIndex = messageIndex + 1
		end
	end

	local finalCanvasSize = math.max(totalHeight, containerHeight)
	content.CanvasSize = UDim2.new(0, 0, 0, finalCanvasSize)
	content.CanvasPosition = Vector2.new(0, finalCanvasSize)
end

function PhoneController:CreateMessage(text, isOwn, parent)
	local bubble = Instance.new("Frame")
	bubble.Name = "MessageBubble"
	bubble.Size = UDim2.new(0, 0, 0, 0)
	bubble.BackgroundColor3 = isOwn and Color3.fromRGB(45, 123, 247) or Color3.fromRGB(233, 233, 235)
	bubble.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.25, 0)
	corner.Parent = bubble

	local stroke = Instance.new("UIStroke")
	stroke.Color = isOwn and Color3.fromRGB(35, 103, 227) or Color3.fromRGB(220, 220, 222)
	stroke.Thickness = 1
	stroke.Transparency = 0.3
	stroke.Parent = bubble

	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "messageText"
	textLabel.Size = UDim2.new(0, 0, 0, 0)
	textLabel.Position = UDim2.new(0, 0, 0, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.TextColor3 = isOwn and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
	textLabel.TextScaled = false
	textLabel.TextWrapped = true
	textLabel.Font = Enum.Font.Gotham
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Top
	textLabel.LineHeight = 1.2
	textLabel.Parent = bubble

	local textSize = Instance.new("UITextSizeConstraint")
	textSize.MaxTextSize = 20
	textSize.MinTextSize = 20
	textSize.Parent = textLabel

	self:ResizeMessage(bubble, text, isOwn)

	return bubble
end

function PhoneController:ResizeMessage(bubble, text, isOwn)
	local textLabel = bubble:FindFirstChild("messageText")
	if not textLabel then return end

	local maxWidth = 250
	local padding = 16
	local minHeight = 24

	task.wait()

	textLabel.Size = UDim2.new(0, maxWidth - padding, 0, 0)
	textLabel.TextWrapped = true
	task.wait()

	local textSize = textLabel.TextBounds

	local actualWidth = math.min(textSize.X, maxWidth - padding) + padding

	local lineHeight = 20
	local charsPerLine = 15
	local estimatedLines = math.ceil(#text / charsPerLine)
	local actualHeight = math.max(estimatedLines * lineHeight + 12, minHeight)

	bubble.Size = UDim2.new(0, actualWidth, 0, actualHeight)

	if isOwn then
		bubble.AnchorPoint = Vector2.new(1, 0)
	else
		bubble.AnchorPoint = Vector2.new(0, 0)
	end

	textLabel.Size = UDim2.new(1, -16, 1, -12)
	textLabel.Position = UDim2.new(0, 8, 0, 6)

	local connection = textLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
		if not bubble or not bubble.Parent then
			return
		end

		task.wait()
		local newTextSize = textLabel.TextBounds
		local newWidth = math.min(newTextSize.X, maxWidth - padding) + padding

		local lineHeight = 20
		local charsPerLine = 15
		local estimatedLines = math.ceil(#text / charsPerLine)
		local newHeight = math.max(estimatedLines * lineHeight + 12, minHeight)

		bubble.Size = UDim2.new(0, newWidth, 0, newHeight)
	end)

	if not State.phone.resize_connections then
		State.phone.resize_connections = {}
	end
	table.insert(State.phone.resize_connections, connection)

	bubble.Destroying:Connect(function()
		if connection and typeof(connection) == "RBXScriptConnection" then
			pcall(function()
				connection:Disconnect()
			end)
		end
	end)
end

--[[ Contact Functions ]]
function PhoneController:PopulateContacts(container)
	if not container then return end

	local contactsButton = container:FindFirstChild("contactsButton")
	if contactsButton then
		contactsButton.Visible = false
	end

	local top = container:FindFirstChild("top")
	if top then
		local callsText = top:FindFirstChild("callsText")
		if callsText and callsText:IsA("TextLabel") then
			callsText.Text = "Contact List"
		end
	end

	local content = container:FindFirstChild("container")
	if not content then return end

	local contactTemplate = content:FindFirstChild("contactButton")
	if not contactTemplate then return end

	for _, child in pairs(content:GetChildren()) do
		if child.Name == "contactButton" and child ~= contactTemplate then
			child:Destroy()
		end
	end

	contactTemplate.Visible = false

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer or game:GetService("RunService"):IsStudio() then
			local displayName = player:GetAttribute("NAME") or player.DisplayName or player.Name or "Unknown User"

			local contactButton = contactTemplate:Clone()
			contactButton.Name = "contactButton"
			contactButton.Visible = true

			local playerText = contactButton:FindFirstChild("playerText")
			if playerText and playerText:IsA("TextLabel") then
				playerText.Text = displayName
			end

			local profileImage = contactButton:FindFirstChild("profileImage") or contactButton:FindFirstChild("contactIcon")
			if profileImage and profileImage:IsA("ImageLabel") then
				local success, thumbnailUrl = pcall(function()
					return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
				end)
				if success then
					profileImage.Image = thumbnailUrl
				end
			end

			contactButton.MouseButton1Click:Connect(function()
				Utility.Sound.Play("UI.MOUSE_CLICK")
				self:OpenContact(player.UserId, displayName)
			end)

			contactButton.Parent = content
		end
	end
end

function PhoneController:OpenContact(targetUserId, displayName)
	State.contacts.current = {
		user_id = targetUserId,
		display_name = displayName
	}

	local contactsContainer = State.ui.gui:FindFirstChild("contactsContainer")
	if contactsContainer then
		contactsContainer.Visible = true
		contactsContainer.ZIndex = 3
		State.phone.current_app = "contact_details"
		self:ShowContact(contactsContainer)
	end
end

function PhoneController:ShowContact(container)
	if not container then return end

	local currentContact = State.contacts.current
	if not currentContact then return end

	local content = container:FindFirstChild("container")
	if not content then return end

	local contactInformation = content:FindFirstChild("contactInformation")
	if contactInformation then
		local contactIcon = contactInformation:FindFirstChild("contactIcon") or contactInformation:FindFirstChild("profileImage")
		if contactIcon and contactIcon:IsA("ImageLabel") then
			local success, thumbnailUrl = pcall(function()
				return Players:GetUserThumbnailAsync(currentContact.user_id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
			end)
			if success then
				contactIcon.Image = thumbnailUrl
			end
		end

		local playerText = contactInformation:FindFirstChild("playerText")
		if playerText and playerText:IsA("TextLabel") then
			playerText.Text = currentContact.display_name or "Unknown User"
		end
	end

	local contactOptions = content:FindFirstChild("contactOptions")
	if contactOptions then
		local phoneApp = contactOptions:FindFirstChild("phoneApp")
		if phoneApp then
			phoneApp.MouseButton1Click:Connect(function()
				Utility.Sound.Play("UI.MOUSE_CLICK")
				self:StartCall(currentContact.user_id, currentContact.display_name or "Unknown User")
			end)
		end

		local messageApp = contactOptions:FindFirstChild("messageApp")
		if messageApp then
			messageApp.MouseButton1Click:Connect(function()
				Utility.Sound.Play("UI.MOUSE_CLICK")
				self:OpenThread(currentContact.user_id, currentContact.display_name or "Unknown User")
			end)
		end
	end

	local permissionsOptions = content:FindFirstChild("permissionsOptions")
	if permissionsOptions then
		local hasHouse = self:CheckHouse()

		if hasHouse then
			permissionsOptions.Visible = true

			local giveAccessButton = permissionsOptions:FindFirstChild("giveAccessButton")
			if giveAccessButton then
				giveAccessButton.MouseButton1Click:Connect(function()
					Utility.Sound.Play("UI.MOUSE_CLICK")
					self:OpenRoommates()
				end)
			end

			local blockFromHomeButton = permissionsOptions:FindFirstChild("blockFromHomeButton")
			if blockFromHomeButton then
				blockFromHomeButton.MouseButton1Click:Connect(function()
					Utility.Sound.Play("UI.MOUSE_CLICK")
					self:ShowConfirmation(CONFIRMATION_TYPES.BLOCK_FROM_HOME, {
						displayName = currentContact.display_name or "Unknown User"
					})
				end)
			end
		else
			permissionsOptions.Visible = false
		end
	end
end

function PhoneController:CheckHouse()
	return State.housing.owns_property
end

function PhoneController:ShowConfirmation(message, onConfirm, onCancel)
	if CONFIRMATION_SETTINGS[message] then
		local confirmationType = message
		local data = onConfirm or {}

		local settings = CONFIRMATION_SETTINGS[confirmationType]
		if settings then
			local confirmMessage = settings.message(data)
			local confirmAction = function()
				settings.action(self, data)
			end

			self:ShowConfirmation(confirmMessage, confirmAction, onCancel)
		end
	elseif type(message) == "string" then
		local confirmGui = PlayerGui:FindFirstChild("ConfirmGui")
		if confirmGui then
			local container = confirmGui:FindFirstChild("container")
			if container then
				confirmGui.Enabled = true
				container.Visible = true

				local mainFrame = container:FindFirstChild("main")
				if mainFrame then
					local textLabel = mainFrame:FindFirstChild("textLabel")
					if textLabel and textLabel:IsA("TextLabel") then
						textLabel.Text = message
					end
				end

				local headerFrame = container:FindFirstChild("header")
				if headerFrame then
					local notificationText = headerFrame:FindFirstChild("notificationText")
					if notificationText and notificationText:IsA("TextLabel") then
						notificationText.Text = "Confirmation"
					end
				end

				local buttonOptions = container:FindFirstChild("buttonOptions")
				if buttonOptions then
					local yesButton = buttonOptions:FindFirstChild("yesButton")
					if yesButton then
						if not yesButton:GetAttribute("ORIGINAL_SIZE") then
							yesButton:SetAttribute("ORIGINAL_SIZE", yesButton.Size)
						end
						yesButton.Size = yesButton:GetAttribute("ORIGINAL_SIZE")

						Utility.Preset.SetupButton(yesButton, {
							onClick = function()
								if onConfirm then
									onConfirm()
								end
								confirmGui.Enabled = false
								container.Visible = false
							end
						})
					end

					local noButton = buttonOptions:FindFirstChild("noButton")
					if noButton then
						if not noButton:GetAttribute("ORIGINAL_SIZE") then
							noButton:SetAttribute("ORIGINAL_SIZE", noButton.Size)
						end
						noButton.Size = noButton:GetAttribute("ORIGINAL_SIZE")

						Utility.Preset.SetupButton(noButton, {
							onClick = function()
								if onCancel then
									onCancel()
								end
								confirmGui.Enabled = false
								container.Visible = false
							end
						})
					end
				end
			end
		end
	end
end

function PhoneController:OpenRoommates()
	local roommatesContainer = State.ui.gui:FindFirstChild("roommatesContainer")
	if roommatesContainer then
		roommatesContainer.Visible = true
		State.phone.current_app = "roommates"
		self:PopulateRoommates(roommatesContainer)
		self:LoadRoommates()
	end
end

function PhoneController:LoadRoommates()
	Controllers.Event:FireServer("House.Permission", {
		action = "getPermissions"
	})
end

--[[ Profile Functions ]]
function PhoneController:GetProfile()
	return State.data.profile or {}
end

function PhoneController:UpdateProfile(profile)
	Controllers.Event:FireServer("Phone.Save", {
		profile = profile
	})
end

function PhoneController:OpenProfile(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if not content then return end

	local profile = self:GetProfile() or {}
	local roleplayNameBase = content:FindFirstChild("roleplayNameBase")
	if roleplayNameBase then
		local nameBox = roleplayNameBase:FindFirstChild("roleplayNameTextBox")
		if nameBox and nameBox:IsA("TextBox") then
			nameBox.Text = profile.roleplayName or ""
		end
		local countText = roleplayNameBase:FindFirstChild("characterCountText")
		if countText and countText:IsA("TextLabel") then
			countText.Text = tostring(#(profile.roleplayName or ""))
		end
	end

	local roleplayBioBase = content:FindFirstChild("roleplayBioBase")
	if roleplayBioBase then
		local bioBox = roleplayBioBase:FindFirstChild("roleplayBioTextBox")
		if bioBox and bioBox:IsA("TextBox") then
			bioBox.Text = profile.roleplayBio or ""
		end
		local countText = roleplayBioBase:FindFirstChild("characterCountText")
		if countText and countText:IsA("TextLabel") then
			countText.Text = tostring(#(profile.roleplayBio or ""))
		end
	end

	local currentRoleBase = content:FindFirstChild("currentRoleBase")
	if currentRoleBase then
		local freshmenRoleButton = currentRoleBase:FindFirstChild("freshmenRoleButton")
		if freshmenRoleButton and freshmenRoleButton:IsA("TextButton") then
			local freshmenText = freshmenRoleButton:FindFirstChild("freshmenText")
			local stroke = freshmenRoleButton:FindFirstChildOfClass("UIStroke")
			local gradient = freshmenRoleButton:FindFirstChildOfClass("UIGradient")

			local function ApplyRole(roleName: string)
				if freshmenText and freshmenText:IsA("TextLabel") then
					freshmenText.Text = roleName
				end
				local colors = ROLE_COLORS[roleName]
				if colors then
					if stroke then
						stroke.Color = colors.Stroke
					end
					if gradient then
						gradient.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, colors.Stroke),
							ColorSequenceKeypoint.new(1, colors.Color)
						})
					end
				end
			end

			local liveRole = Players.LocalPlayer:GetAttribute("ROLE")
			if type(liveRole) ~= "string" or liveRole == "" then
				liveRole = profile.currentRole or "Freshmen"
			end
			ApplyRole(liveRole)
		end
	end
end

function PhoneController:HandleRoleChange(container)
	local roleGui = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("RoleGui")
	local roleContainer = roleGui and roleGui:FindFirstChild("container")
	local wasOpen = false
	if roleContainer and roleContainer:IsA("Frame") then
		wasOpen = roleContainer.Visible == true
	elseif roleGui and roleGui:IsA("ScreenGui") then
		wasOpen = roleGui.Enabled == true
	end

	local originalPos = container.Position
	local reopened = false
	local roleConn, roleVisibleConn, roleEnabledConn

	local function disconnectAll()
		if roleConn then roleConn:Disconnect() roleConn = nil end
		if roleVisibleConn then roleVisibleConn:Disconnect() roleVisibleConn = nil end
		if roleEnabledConn then roleEnabledConn:Disconnect() roleEnabledConn = nil end
	end

	local function reopen()
		if reopened then return end
		reopened = true
		disconnectAll()
		container.Visible = true
		Utility.Controller.To(container, { Position = originalPos }, {
			duration = 0.25,
			easingStyle = Utility.Controller.Easing.Quad,
			easingDirection = Utility.Controller.Easing.Out
		})
	end

	local initialRole = Players.LocalPlayer:GetAttribute("ROLE") or ""
	roleConn = Players.LocalPlayer:GetAttributeChangedSignal("ROLE"):Connect(function()
		local newRole = Players.LocalPlayer:GetAttribute("ROLE") or ""
		if newRole ~= initialRole then
			reopen()
		end
	end)

	if roleContainer and roleContainer:IsA("Frame") then
		roleVisibleConn = roleContainer:GetPropertyChangedSignal("Visible"):Connect(function()
			local openNow = roleContainer.Visible == true
			if not openNow then
				reopen()
			end
		end)
	elseif roleGui and roleGui:IsA("ScreenGui") then
		roleEnabledConn = roleGui:GetPropertyChangedSignal("Enabled"):Connect(function()
			local openNow = roleGui.Enabled == true
			if not openNow then
				reopen()
			end
		end)
	end

	local x = container.Position.X
	Utility.Controller.To(container, { Position = UDim2.new(x.Scale, x.Offset, 1.5, 0) }, {
		duration = 0.25,
		easingStyle = Utility.Controller.Easing.Quad,
		easingDirection = Utility.Controller.Easing.In,
		onComplete = function()
			container.Visible = false
			if not wasOpen then
				Controllers.Event:Fire("Role.Toggle")
			end
		end
	})
end

--[[ Settings Functions ]]
function PhoneController:UpdateToggleButton(base, button, isEnabled)
	if not base or not button then return end

	local enabledColor = Color3.fromRGB(116, 213, 113)
	local disabledColor = Color3.fromRGB(233, 233, 236)
	local enabledPos = UDim2.new(0.75, 0, 0.5, 0)
	local disabledPos = UDim2.new(0.26, 0, 0.5, 0)

	Utility.Controller.To(base, {BackgroundColor3 = isEnabled and enabledColor or disabledColor}, {duration = 0.2})
	Utility.Controller.To(button, {Position = isEnabled and enabledPos or disabledPos}, {duration = 0.2})
end

function PhoneController:UpdatePlayer(content)
	if not content then return end

	local playerInformation = content:FindFirstChild("playerInformation")
	if playerInformation then
		local profileImage = playerInformation:FindFirstChild("profileImage") or playerInformation:FindFirstChild("contactIcon")
		local playerNameText = playerInformation:FindFirstChild("playerNameText")

		if profileImage and profileImage:IsA("ImageLabel") then
			local success, thumbnailUrl = pcall(function()
				return Players:GetUserThumbnailAsync(Players.LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
			end)
			if success then
				profileImage.Image = thumbnailUrl
			end
		end

		if playerNameText and playerNameText:IsA("TextLabel") then
			playerNameText.Text = Players.LocalPlayer:GetAttribute("NAME") or Players.LocalPlayer.DisplayName or Players.LocalPlayer.Name
		end
	end
end

function PhoneController:ToggleSetting(settingKey, defaultValue, action, extraData)
	local settings = State.data.settings or {}

	if settings[settingKey] == nil then settings[settingKey] = defaultValue end
	settings[settingKey] = not settings[settingKey]
	State.data.settings = settings

	self:UpdateGui(State.ui.gui:FindFirstChild("settingsContainer"))

	local eventData = {
		action = action,
		enabled = settings[settingKey]
	}

	if extraData then
		for key, value in pairs(extraData) do
			eventData[key] = value
		end
	end

	Controllers.Event:FireServer("Phone.Settings", eventData)
	return settings[settingKey]
end

function PhoneController:OpenSettings(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if content then
		self:UpdatePlayer(content)
	end

	self:UpdateGui(container)
	self:HdieDot()
end

function PhoneController:HdieDot()
	local homeContainer = State.ui.containers.home
	if not homeContainer then return end

	local redDot = homeContainer:FindFirstChild("RedDot")
	if redDot then
		redDot.Visible = false
	end
end

function PhoneController:UpdateGui(container)
	local settings = State.data.settings or {}

	if settings.messages == nil then settings.messages = true end
	if settings.calls == nil then settings.calls = true end
	if settings.doorbell == nil then settings.doorbell = true end
	if settings.paparazzi == nil then settings.paparazzi = false end
	if settings.securityCameras == nil then settings.securityCameras = false end

	local notificationsContainer = State.ui.gui:FindFirstChild("notificationsContainer")
	if notificationsContainer then
		local notificationsContent = notificationsContainer:FindFirstChild("container")
		if notificationsContent then
			self:UpdateToggleButton(
				notificationsContent:FindFirstChild("messagesButton") and notificationsContent:FindFirstChild("messagesButton"):FindFirstChild("disabledBase"),
				notificationsContent:FindFirstChild("messagesButton") and notificationsContent:FindFirstChild("messagesButton"):FindFirstChild("disabledBase") and notificationsContent:FindFirstChild("messagesButton"):FindFirstChild("disabledBase"):FindFirstChild("disabledButton"),
				settings.messages
			)

			self:UpdateToggleButton(
				notificationsContent:FindFirstChild("callsButton") and notificationsContent:FindFirstChild("callsButton"):FindFirstChild("disabledBase"),
				notificationsContent:FindFirstChild("callsButton") and notificationsContent:FindFirstChild("callsButton"):FindFirstChild("disabledBase") and notificationsContent:FindFirstChild("callsButton"):FindFirstChild("disabledBase"):FindFirstChild("disabledButton"),
				settings.calls
			)

			self:UpdateToggleButton(
				notificationsContent:FindFirstChild("doorbellButton") and notificationsContent:FindFirstChild("doorbellButton"):FindFirstChild("enableBase"),
				notificationsContent:FindFirstChild("doorbellButton") and notificationsContent:FindFirstChild("doorbellButton"):FindFirstChild("enableBase") and notificationsContent:FindFirstChild("doorbellButton"):FindFirstChild("enableBase"):FindFirstChild("enableButton"),
				settings.doorbell
			)
		end
	end

	if container then
		local content = container:FindFirstChild("container")
		if content then
			local paparazziButton = content:FindFirstChild("paparazziButton")
			if paparazziButton then
				local paparazziGamePassId, paparazziGamePass, hasPaparazzi = Modules.Market:CheckOwnership("paparazzi", Players.LocalPlayer)
				if hasPaparazzi then
					paparazziButton.Visible = true
					local disabledBase = paparazziButton:FindFirstChild("disabledBase")
					local disabledButton = disabledBase and disabledBase:FindFirstChild("disabledButton")
					self:UpdateToggleButton(disabledBase, disabledButton, settings.paparazzi)
				else
					paparazziButton.Visible = false
				end
			end

			local securityCameraButton = content:FindFirstChild("securityCameraButton")
			if securityCameraButton then
				local securityGamePassId, securityGamePass, hasSecurity = Modules.Market:CheckOwnership("security", Players.LocalPlayer)
				if hasSecurity then
					securityCameraButton.Visible = true
					local enableBase = securityCameraButton:FindFirstChild("enableBase")
					local enableButton = enableBase and enableBase:FindFirstChild("enableButton")
					self:UpdateToggleButton(enableBase, enableButton, settings.securityCameras)
				else
					securityCameraButton.Visible = false
				end
			end
		end
	end
end

function PhoneController:ApplyWallpaper(wallpaperId)
	if not State.ui.gui then return end

	local lockedContainer = State.ui.gui:FindFirstChild("lockedContainer")
	if not lockedContainer then return end

	local wallpaperImage = lockedContainer:FindFirstChild("wallpaperImage")
	if wallpaperImage then
		if wallpaperId and wallpaperId ~= "none" then
			local wallpaperContainer = State.ui.gui:FindFirstChild("wallpaperContainer")
			if wallpaperContainer then
				local wallpaperContent = wallpaperContainer:FindFirstChild("container")
				if wallpaperContent then
					local wallpaperButton = wallpaperContent:FindFirstChild(wallpaperId .. "WallpaperBase")
					if wallpaperButton then
						local wallpapers = self:GetWallpaper()
						local wallpaperData = nil

						for _, wallpaper in ipairs(wallpapers) do
							if wallpaper.id == wallpaperId then
								wallpaperData = wallpaper
								break
							end
						end

						if wallpaperData and wallpaperData.imageId then
							for _, child in pairs(wallpaperImage:GetChildren()) do
								if child:IsA("UIGradient") then
									child:Destroy()
								end
							end
							wallpaperImage.Image = "rbxassetid://" .. wallpaperData.imageId
						else
							local gradient = wallpaperButton:FindFirstChildOfClass("UIGradient")
							if gradient then
								for _, child in pairs(wallpaperImage:GetChildren()) do
									if child:IsA("UIGradient") then
										child:Destroy()
									end
								end
								local newGradient = gradient:Clone()
								newGradient.Parent = wallpaperImage
							end
							wallpaperImage.Image = ""
						end
					end
				end
			end
		else
			for _, child in pairs(wallpaperImage:GetChildren()) do
				if child:IsA("UIGradient") then
					child:Destroy()
				end
			end
			wallpaperImage.Image = ""
		end
	end
end

function PhoneController:ToggleWallpaper(wallpaperId)
	local phoneData = State.data.phone or {}
	local currentWallpaper = phoneData.currentWallpaper

	if currentWallpaper == nil then
		currentWallpaper = "pink"
	end

	local isCurrentlyEquipped = wallpaperId == currentWallpaper

	if isCurrentlyEquipped then
		phoneData.currentWallpaper = "none"
		self:ApplyWallpaper("none")
		Controllers.Event:FireServer("Phone.Settings", {
			action = "unequipWallpaper",
			wallpaperId = wallpaperId
		})
	else
		phoneData.currentWallpaper = wallpaperId
		self:ApplyWallpaper(wallpaperId)
		Controllers.Event:FireServer("Phone.Settings", {
			action = "equipWallpaper",
			wallpaperId = wallpaperId
		})
	end

	State.data.phone = phoneData
	local wallpaperContainer = State.ui.gui:FindFirstChild("wallpaperContainer")
	if wallpaperContainer then
		local wallpaperContent = wallpaperContainer:FindFirstChild("container")
		if wallpaperContent then
			self:SetupWallpapers(wallpaperContent, true)
		end
	end
end

function PhoneController:PurchaseWallpaper(wallpaperId)
	local phoneData = State.data.phone or {}
	local ownedWallpapers = phoneData.wallpapers or {}

	if ownedWallpapers[wallpaperId] then
		return
	end

	for productId, product in pairs(Modules.Market.Products) do
		if product.category == "Wallpaper" and product.name:lower():find(wallpaperId:lower()) then
			Controllers.Event:FireServer("Market.Purchase", {
				purchaseType = "product",
				purchaseId = productId,
				metadata = {
					wallpaperId = wallpaperId,
					price = product.price
				}
			})
			return
		end
	end
end

function PhoneController:GetWallpaper()
	local phoneData = State.data.phone or {}
	local ownedWallpapers = phoneData.wallpapers or {}
	local currentWallpaper = phoneData.currentWallpaper

	if currentWallpaper == nil then
		currentWallpaper = "pink"
	end

	local wallpapers = {}

	local pinkWallpaper = {
		id = "pink",
		name = "Pink Wallpaper",
		price = 0,
		owned = true,
		equipped = currentWallpaper == "pink",
		imageId = WALLPAPER_IMAGES.pink
	}
	table.insert(wallpapers, pinkWallpaper)

	for productId, product in pairs(Modules.Market.Products) do
		if product.category == "Wallpaper" then
			local wallpaperId = product.name:lower():gsub(" wallpaper", "")
			local wallpaperData = {
				id = wallpaperId,
				name = product.name,
				price = product.price,
				owned = ownedWallpapers[wallpaperId],
				equipped = wallpaperId == currentWallpaper
			}
			table.insert(wallpapers, wallpaperData)
		end
	end

	return wallpapers
end

function PhoneController:SetupWallpapers(container, skipConnections)
	if not container then return end

	local wallpapers = self:GetWallpaper()

	for _, wallpaper in ipairs(wallpapers) do
		local wallpaperButton = container:FindFirstChild(wallpaper.id .. "WallpaperBase")
		if wallpaperButton then
			local robuxPurchaseButton = wallpaperButton:FindFirstChild("robuxPurchaseButton")
			local robuxAmountText = robuxPurchaseButton and robuxPurchaseButton:FindFirstChild("robuxAmountText")

			if robuxAmountText then
				if wallpaper.owned then
					robuxAmountText.Text = wallpaper.equipped and "Unequip" or "Equip"
				else
					robuxAmountText.Text = tostring(wallpaper.price)
				end
			end

			if wallpaper.owned then
				if wallpaper.equipped then
					if robuxPurchaseButton then
						robuxPurchaseButton.BackgroundColor3 = PURCHASE_COLORS.UNEQUIP
					end
				else
					if robuxPurchaseButton then
						robuxPurchaseButton.BackgroundColor3 = PURCHASE_COLORS.EQUIP
					end
				end

				local robuxIcon = robuxPurchaseButton and robuxPurchaseButton:FindFirstChild("robuxIcon")
				if robuxIcon then
					robuxIcon.Visible = false
				end
			else
				if robuxPurchaseButton then
					robuxPurchaseButton.BackgroundColor3 = PURCHASE_COLORS.PURCHASE
				end

				local robuxIcon = robuxPurchaseButton and robuxPurchaseButton:FindFirstChild("robuxIcon")
				if robuxIcon then
					robuxIcon.Visible = true
				end
			end

			if not skipConnections and robuxPurchaseButton and (robuxPurchaseButton:IsA("TextButton") or robuxPurchaseButton:IsA("ImageButton")) then
				robuxPurchaseButton.MouseButton1Click:Connect(function()
					Utility.Sound.Play("UI.MOUSE_CLICK")
					if wallpaper.owned then
						self:ToggleWallpaper(wallpaper.id)
					else
						self:PurchaseWallpaper(wallpaper.id)
					end
				end)
			end
		end
	end
end

--[[ Items Functions ]]
function PhoneController:PopulateItems(container)
	if not container then
		return
	end

	local top = container:FindFirstChild("top")
	if top then
		local itemsText = top:FindFirstChild("itemsText")
		if itemsText and itemsText:IsA("TextLabel") then
			itemsText.Text = "Items"
		end
	end

	local searchBar = container:FindFirstChild("searchBar")
	if searchBar and searchBar:IsA("TextBox") then
		searchBar.Changed:Connect(function()
			local scrollingFrame = container:FindFirstChild("ScrollingFrame")
			if scrollingFrame then
				local top = container:FindFirstChild("top")
				local sortByButton = top and top:FindFirstChild("sortByButton")
				local currentCategory = "All"

				if sortByButton then
					local allText = sortByButton:FindFirstChild("allText")
					if allText then
						currentCategory = allText.Text
					end
				end

				self:PopulateSlots(scrollingFrame, currentCategory, searchBar.Text, "items")
			end
		end)
	end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if scrollingFrame then
		local itemTemplate = scrollingFrame:FindFirstChild("itemSlot")
		if itemTemplate then
			local hasItems = false
			for _, child in pairs(scrollingFrame:GetChildren()) do
				if child.Name == "itemSlot" and child ~= itemTemplate then
					hasItems = true
					break
				end
			end

			if not hasItems then
				self:PopulateSlots(scrollingFrame, "All", "", "items")
			end
		end
	end

	local sortByButton = top and top:FindFirstChild("sortByButton")
	if sortByButton then
		if State.phone.sort_items then
			State.phone.sort_items:Disconnect()
		end
		State.phone.sort_items = sortByButton.MouseButton1Click:Connect(function()
			Utility.Sound.Play("UI.MOUSE_CLICK")
			self:ToggleOptions(container)
		end)
	end

	local sortByOptions = container:FindFirstChild("sortByOptions")
	if sortByOptions then
		sortByOptions.Visible = false
		if not State.phone.items_setup then
			self:SetupOptions(sortByOptions, "items")
			State.phone.items_setup = true
		end
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:ToggleOptions(container)
	local sortByOptions = container:FindFirstChild("sortByOptions")
	if not sortByOptions then return end

	sortByOptions.Visible = not sortByOptions.Visible
end

function PhoneController:CleanupCall()
	for _, connection in pairs(State.phone.call_connections) do
		if connection then
			connection:Disconnect()
		end
	end
	State.phone.call_connections = {}
end

function PhoneController:SetupOptions(sortByOptions, dataType)
	local connections
	if dataType == "vehicles" then
		connections = State.phone.vehicle_dropdown_connections
	elseif dataType == "emotes" then
		connections = State.phone.emote_dropdown_connections
	else
		connections = State.phone.dropdown_connections
	end

	for _, connection in pairs(connections or {}) do
		if connection then
			connection:Disconnect()
		end
	end

	if dataType == "vehicles" then
		State.phone.vehicle_dropdown_connections = {}
		connections = State.phone.vehicle_dropdown_connections
	elseif dataType == "emotes" then
		State.phone.emote_dropdown_connections = {}
		connections = State.phone.emote_dropdown_connections
	else
		State.phone.dropdown_connections = {}
		connections = State.phone.dropdown_connections
	end

	local categories = {
		{ name = "All", displayName = "All" },
		{ name = "Food", displayName = "Food" },
		{ name = "Drinks", displayName = "Drinks" },
		{ name = "Security", displayName = "Security" },
		{ name = "Nurse", displayName = "Nurse" },
		{ name = "Extras", displayName = "Extras" },
		{ name = "Cars", displayName = "Cars" },
		{ name = "Air", displayName = "Air" },
		{ name = "Boats", displayName = "Boats" },
		{ name = "Dances", displayName = "Dances" },
		{ name = "Cheer", displayName = "Cheer" },
		{ name = "Emotes", displayName = "Emotes" }
	}

	for _, category in pairs(categories) do
		local buttonBase = sortByOptions:FindFirstChild(category.name:lower() .. "ButtonBase")
		if buttonBase then
			local button = buttonBase:FindFirstChild(category.name:lower() .. "Button")
			if button then
				local connection = button.MouseButton1Click:Connect(function()
					Utility.Sound.Play("UI.MOUSE_CLICK")
					self:SelectCategory(category.name, sortByOptions, dataType)
				end)
				table.insert(connections, connection)
			end
		end
	end

	local allButtonsBase = sortByOptions:FindFirstChild("allButtonsBase")
	if allButtonsBase then
		local allButton = allButtonsBase:FindFirstChild("allButton")
		if allButton then
			local connection = allButton.MouseButton1Click:Connect(function()
				Utility.Sound.Play("UI.MOUSE_CLICK")
				self:SelectCategory("All", sortByOptions, dataType)
			end)
			table.insert(connections, connection)
		end
	end
end

function PhoneController:SelectCategory(categoryName, sortByOptions, dataType)
	local container = sortByOptions.Parent
	if not container then return end

	local top = container:FindFirstChild("top")
	if top then
		local sortByButton = top:FindFirstChild("sortByButton")
		if sortByButton then
			local allText = sortByButton:FindFirstChild("allText")
			if allText then
				allText.Text = categoryName
			end
		end
	end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if scrollingFrame then
		local searchBar = container:FindFirstChild("searchBar")
		local searchTerm = searchBar and searchBar:IsA("TextBox") and searchBar.Text or ""
		self:PopulateSlots(scrollingFrame, categoryName, searchTerm, dataType or "items")
	end

	local gradientColors
	if dataType == "vehicles" then
		gradientColors = {Color3.fromRGB(85, 199, 255), Color3.fromRGB(80, 88, 234)}
	elseif dataType == "emotes" then
		gradientColors = {Color3.fromRGB(235, 56, 173), Color3.fromRGB(236, 51, 35)}
	else
		gradientColors = {Color3.fromRGB(151, 219, 118), Color3.fromRGB(101, 221, 170)}
	end

	self:UpdateGradients(sortByOptions, categoryName, gradientColors)
	self:ToggleOptions(container)
end

function PhoneController:UpdateGradients(sortByOptions, selectedCategory, gradientColors)
	local categories = {
		{ name = "All", displayName = "All" },
		{ name = "Food", displayName = "Food" },
		{ name = "Drinks", displayName = "Drinks" },
		{ name = "Security", displayName = "Security" },
		{ name = "Nurse", displayName = "Nurse" },
		{ name = "Extras", displayName = "Extras" },
		{ name = "Cars", displayName = "Cars" },
		{ name = "Air", displayName = "Air" },
		{ name = "Boats", displayName = "Boats" },
		{ name = "Dances", displayName = "Dances" },
		{ name = "Cheer", displayName = "Cheer" },
		{ name = "Emotes", displayName = "Emotes" }
	}

	for _, category in pairs(categories) do
		local buttonBase = sortByOptions:FindFirstChild(category.name:lower() .. "ButtonBase")
		if buttonBase then
			local button = buttonBase:FindFirstChild(category.name:lower() .. "Button")
			if button then
				if category.name == selectedCategory then
					local uiGradient = button:FindFirstChild("UIGradient")
					if not uiGradient then
						uiGradient = Instance.new("UIGradient")
						uiGradient.Parent = button
					end
					uiGradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, gradientColors[1]),
						ColorSequenceKeypoint.new(1, gradientColors[2])
					})
				else
					local uiGradient = button:FindFirstChild("UIGradient")
					if uiGradient then
						uiGradient:Destroy()
					end
				end
			end
		end
	end

	local allButtonsBase = sortByOptions:FindFirstChild("allButtonsBase")
	if allButtonsBase then
		local allButton = allButtonsBase:FindFirstChild("allButton")
		if allButton then
			if "All" == selectedCategory then
				local uiGradient = allButton:FindFirstChild("UIGradient")
				if not uiGradient then
					uiGradient = Instance.new("UIGradient")
					uiGradient.Parent = allButton
				end
				uiGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, gradientColors[1]),
					ColorSequenceKeypoint.new(1, gradientColors[2])
				})
			else
				local uiGradient = allButton:FindFirstChild("UIGradient")
				if uiGradient then
					uiGradient:Destroy()
				end
			end
		end
	end
end

function PhoneController:PopulateSlots(scrollingFrame, category, searchTerm, dataType)
	searchTerm = searchTerm or ""
	if not scrollingFrame then return end

	if dataType == "items" then
		local itemTemplate = scrollingFrame:FindFirstChild("itemSlot")
		if not itemTemplate then return end

		for _, child in pairs(scrollingFrame:GetChildren()) do
			if child.Name == "itemSlot" and child ~= itemTemplate then
				local imageButton = child:FindFirstChild("ImageButton")
				if imageButton then
					Utility.Preset.CleanupButton(imageButton)
				end
				child:Destroy()
			end
		end

		local allItems = Modules.Object.Templates.ITEMS
		local itemsToShow = {}

		if category and category ~= "All" then
			for itemName, itemData in pairs(allItems) do
				if itemData.Defaults and itemData.Defaults.Properties then
					local itemCategory = itemData.Defaults.Properties.Category
					if itemCategory == category then
						itemsToShow[itemName] = itemData
					end
				end
			end
		else
			itemsToShow = allItems
		end

		if searchTerm and searchTerm ~= "" and searchTerm ~= "Search" then
			local filteredItems = {}
			local searchLower = string.lower(searchTerm)

			for itemName, itemData in pairs(itemsToShow) do
				local itemNameLower = string.lower(itemName)
				if string.find(itemNameLower, searchLower, 1, true) then
					filteredItems[itemName] = itemData
				end
			end

			itemsToShow = filteredItems
		end

		for itemName, itemData in pairs(itemsToShow) do
			local itemSlot = itemTemplate:Clone()
			itemSlot.Name = "itemSlot"
			itemSlot.Visible = true

			local imageButton = itemSlot:FindFirstChild("ImageButton")
			if imageButton then
				imageButton:SetAttribute("ITEM", itemName)

				if itemData.Defaults and itemData.Defaults.Properties and itemData.Defaults.Properties.ImageId then
					local imageId = itemData.Defaults.Properties.ImageId
					imageButton.Image = "rbxassetid://" .. imageId
					imageButton.BackgroundTransparency = 1
					imageButton.ImageTransparency = 0
				end

				Utility.Preset.SetupButton(imageButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						self:ToggleEquip(itemName, itemData, itemSlot)
					end
				})
			end

			local checkMarkButton = itemSlot:FindFirstChild("checkMarkButton")
			if checkMarkButton then
				checkMarkButton.Visible = State.inventory and State.inventory[itemName] == true
			end
			itemSlot.Parent = scrollingFrame
		end

		itemTemplate.Visible = false
	elseif dataType == "vehicles" then
		local allVehicles = Modules.Object.Templates.VEHICLES
		local vehiclesToShow = {}

		if category and category ~= "All" then
			for vehicleName, vehicleData in pairs(allVehicles) do
				if vehicleData.Defaults and vehicleData.Defaults.Properties then
					local vehicleCategory = vehicleData.Defaults.Properties.Category or "Cars"
					if vehicleCategory == category then
						vehiclesToShow[vehicleName] = vehicleData
					end
				end
			end
		else
			vehiclesToShow = allVehicles
		end

		if searchTerm and searchTerm ~= "" and searchTerm ~= "Search" then
			local filteredVehicles = {}
			local searchLower = string.lower(searchTerm)

			for vehicleName, vehicleData in pairs(vehiclesToShow) do
				local vehicleNameLower = string.lower(vehicleName)
				if string.find(vehicleNameLower, searchLower, 1, true) then
					filteredVehicles[vehicleName] = vehicleData
				end
			end

			vehiclesToShow = filteredVehicles
		end

		local vehicleTemplate = scrollingFrame:FindFirstChild("vehicleButton")
		local premiumVehicleTemplate = scrollingFrame:FindFirstChild("premiumVehicleButton")
		local rewardButtonTemplate = scrollingFrame:FindFirstChild("rewardButton")

		if not vehicleTemplate or not premiumVehicleTemplate then
			return
		end

		vehicleTemplate.Visible = false
		premiumVehicleTemplate.Visible = false
		rewardButtonTemplate.Visible = false

		for _, child in pairs(scrollingFrame:GetChildren()) do
			if child:IsA("ImageButton") and child.Name:match("^vehicleButton") and child ~= vehicleTemplate and child ~= premiumVehicleTemplate and child ~= rewardButtonTemplate then
				child:Destroy()
			end
		end

		local vehicleCount = 0
		for vehicleName, vehicleData in pairs(vehiclesToShow) do
			local template = vehicleTemplate
			if vehicleData.Defaults and vehicleData.Defaults.Properties then
				if (vehicleData.Defaults.Properties.RequiresGroup or vehicleData.Defaults.Properties.RequiresGroupReward) and rewardButtonTemplate then
					template = rewardButtonTemplate
				elseif vehicleData.Defaults.Properties.RequiresGamePass then
					template = premiumVehicleTemplate
				end
			end
			local vehicleButton = template:Clone()
			vehicleButton.Name = "vehicleButton" .. vehicleCount
			vehicleButton.Parent = scrollingFrame

			local vehicleImage = vehicleButton:FindFirstChild("vehicleImage")
			if vehicleImage and vehicleData.Defaults and vehicleData.Defaults.Properties and vehicleData.Defaults.Properties.ImageId then
				local imageId = vehicleData.Defaults.Properties.ImageId
				vehicleImage.Image = "rbxassetid://" .. imageId
			end

			vehicleButton.Visible = true

			vehicleButton.MouseButton1Click:Connect(function()
				Utility.Sound.Play("UI.MOUSE_CLICK")

				if vehicleData.Defaults and vehicleData.Defaults.Properties then
					if vehicleData.Defaults.Properties.RequiresGroup then
						local groupId = vehicleData.Defaults.Properties.GroupId
						local hasGroup = Modules.Market:CheckGroup(groupId, Players.LocalPlayer)
						if not hasGroup then
							return
						end
					elseif vehicleData.Defaults.Properties.RequiresGamePass then
						local gamePassType = vehicleData.Defaults.Properties.GamePassType
						local gamePassId, gamePass, hasGamePass = Modules.Market:CheckOwnership(gamePassType, Players.LocalPlayer)
						if gamePass and not hasGamePass then
							Controllers.Event:FireServer("Market.Purchase", {
								purchaseType = "gamePass",
								purchaseId = gamePassId
							})
							return
						end
					end
				end

				Controllers.Event:FireServer("Vehicle.Select", { vehicleId = vehicleName })
			end)

			vehicleCount = vehicleCount + 1
		end

		vehicleTemplate.Visible = false
		premiumVehicleTemplate.Visible = false
	elseif dataType == "emotes" then
		if State.phone.use_catalog_emotes then
			local searchParams = {
				AssetType = {Enum.AvatarAssetType.EmoteAnimation}
			}

			if searchTerm and searchTerm ~= "" and searchTerm ~= "Search" then
				searchParams.SearchKeyword = searchTerm
			end

			local animations = Controllers.Event:FireServer("Catalog.Search", searchParams, 1)

			if animations then
				self:RenderEmotes(animations)
			end
		else
			self:FilterEmotes(category, searchTerm)
		end
	end
end

function PhoneController:ToggleEquip(itemName, itemData, itemSlot)
	if not itemData.Defaults or not itemData.Defaults.Properties then return end

	local equipToCharacter = itemData.Properties and itemData.Properties.EquipToCharacter == true
	local isEquipped = State.inventory and State.inventory[itemName] == true

	if isEquipped then
		if State.inventory then
			State.inventory[itemName] = nil
		end
		self:RemoveTool(itemName)

		if not equipToCharacter then
			self:UnequipTool(itemName)
			Controllers.Event:FireServer("Phone.Item", { itemName = itemName })
		else
			local player = Players.LocalPlayer
			if player and player.Character then
				local normalizedItemName = string.gsub(itemName, "%s+", "")
				local existingAccessory = player.Character:FindFirstChild(normalizedItemName)
				if existingAccessory then
					Controllers.Event:FireServer("Phone.Item", { itemName = itemName, itemData = itemData })
				end
			end
		end
	else
		if itemData.Defaults.Properties.RequiresGamePass then
			local gamePassType = itemData.Defaults.Properties.GamePassType
			local gamePassId, gamePass, hasGamePass = Modules.Market:CheckOwnership(gamePassType, Players.LocalPlayer)
			if gamePass and not hasGamePass then
				Controllers.Event:FireServer("Market.Purchase", {
					purchaseType = "gamePass",
					purchaseId = gamePassId
				})
				return
			end
		end

		if not State.inventory then
			State.inventory = {}
		end
		State.inventory[itemName] = true
		self:AddTool(itemName, itemData)

		if not equipToCharacter then
			Controllers.Event:FireServer("Phone.Item", { itemName = itemName, itemData = itemData })
		end
	end

	local checkMarkButton = itemSlot:FindFirstChild("checkMarkButton")
	if checkMarkButton then
		checkMarkButton.Visible = not isEquipped
	end
end

function PhoneController:RefreshItems()
	local itemsContainer = State.ui.containers.items
	if itemsContainer and itemsContainer.Visible then
		self:UpdateSlots()
	end
end

function PhoneController:UpdateSlots()
	local itemsContainer = State.ui.containers.items
	if not itemsContainer then return end

	local scrollingFrame = itemsContainer:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	for _, child in pairs(scrollingFrame:GetChildren()) do
		if child.Name == "itemSlot" then
			local imageButton = child:FindFirstChild("ImageButton")
			if imageButton then
				local itemName = imageButton:GetAttribute("ITEM")
				if itemName then
					local checkMarkButton = child:FindFirstChild("checkMarkButton")
					if checkMarkButton then
						local isEquipped = State.inventory and State.inventory[itemName] == true
						checkMarkButton.Visible = isEquipped
					end
				end
			end
		end
	end
end

--[[ Avatar Functions ]]
function PhoneController:OpenAvatar()
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if avatarGui and avatarGui.Enabled then
		return
	end

	local character = LocalPlayer.Character
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid and humanoid.SeatPart then
			local notification = {
				title = "Cannot Open Avatar",
				message = "You cannot open the avatar editor while seated in a vehicle.",
				appId = "avatar"
			}
			self:ReceiveNotification(notification)
			return
		end
	end

	if avatarGui then
		if State.phone.is_open then
			State.phone.transitioning = false
			self:ClosePhone()
		end

		self:CleanupResize()
		self:CleanupAvatarCharacterControls()
		self:CleanupColorPickerControls()

		State.current_app = "avatar"
		State.currentAvatarTab = "clothing"
		State.currentAvatarSubTab = "all"
		State.avatar.currentTab = "clothing"
		State.avatar.currentSubTab = "all"
		State.avatar.currentPage = 1
		State.avatar.currentSearch = ""
		State.avatar.hitLastPage = false
		State.avatar.scrollDebounce = false
		State.avatar.cameraDistance = 12
		State.avatar.isDragging = false
		State.avatar.characterRotation = 0
		State.avatar.cameraConnections = {}

		self:SetPhoneButton(false)

		self:StopAllEmotes()
		self:UnequipAllItems()

		local player = Players.LocalPlayer
		if player and player.Character then
			local phoneTool = player.Character:FindFirstChild("Phone")
			if phoneTool and phoneTool:IsA("Tool") then
				phoneTool:Destroy()
			end
		end

		avatarGui.Enabled = true

		self:AnchorCharacter(true)

		self:SetAvatarEditorCamera()
		self:SetupAvatarCharacterControls()

		local closeButton = avatarGui:FindFirstChild("closeButton")
		if closeButton then
			Utility.Preset.SetupButton(closeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:CloseAvatar()
					self:OpenPhone()
				end
			})
		end

		local buttonSelectionContainer = avatarGui:FindFirstChild("buttonSelectionContainer")
		if buttonSelectionContainer then
			local doneButton = buttonSelectionContainer:FindFirstChild("doneButton")
			if doneButton then
				Utility.Preset.SetupButton(doneButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						self:CloseAvatar()
						self:OpenPhone()
					end
				})
			end

			local backArrowButton = buttonSelectionContainer:FindFirstChild("backArrowButton")
			if backArrowButton then
				Utility.Preset.SetupButton(backArrowButton, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						self:ShowConfirmation(CONFIRMATION_TYPES.RESET_AVATAR)
					end
				})
			end
		end

		self:SetupAvatarGui(avatarGui)
		self:SetupAvatarSearch(avatarGui)
		self:SwitchAvatarTab("clothing")
	else
		local notification = {
			title = "Avatar",
			message = "Avatar editor not available",
			appId = "avatar"
		}
		self:ReceiveNotification(notification)
	end
end

function PhoneController:CloseAvatar()
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui or not avatarGui.Enabled then
		return
	end

	Controllers.Event:FireServer("Catalog.Store")

	State.current_app = nil

	self:CleanupAvatarCharacterControls()
	self:CleanupColorPickerControls()
	self:CleanupResize()
	self:AnchorCharacter(false)
	self:ResetCamera()
	self:StopAllEmotes()
	self:UnequipAllItems()

	avatarGui.Enabled = false

	self:SetPhoneButton(true)
end

function PhoneController:SetupAvatarGui(avatarGui)
	if not avatarGui then return end

	local clothingContainer = avatarGui:FindFirstChild("clothingContainer")
	if clothingContainer then
		self:SetupAvatarContainer(clothingContainer, "clothing")
	end

	local outfitsContainer = avatarGui:FindFirstChild("outfitsContainer")
	if outfitsContainer then
		self:SetupAvatarContainer(outfitsContainer, "outfits")
		self:SetupOutfitsContainer(outfitsContainer)
	end

	local animationsContainer = avatarGui:FindFirstChild("animationsContainer")
	if animationsContainer then
		self:SetupAvatarContainer(animationsContainer, "animations")
	end

	local bodyContainer = avatarGui:FindFirstChild("bodyContainer")
	if bodyContainer then
		self:SetupAvatarContainer(bodyContainer, "body")
	end

	local itemHotbarContainer = avatarGui:FindFirstChild("itemHotbarContainer")
	if itemHotbarContainer then
		itemHotbarContainer.Visible = true
		self:SetupAvatarItemHotbar(itemHotbarContainer)
	end
end

function PhoneController:SetupAvatarContainer(container, containerType)
	if not container then return end

	local closeButton = container:FindFirstChild("closeButton")
	if closeButton then
		Utility.Preset.SetupButton(closeButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:CloseAvatar()
				self:OpenPhone()
			end
		})
	end

	local header = container:FindFirstChild("header")
	if header then
		self:SetupAvatarHeader(header, containerType)
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		if containerType == "animations" or containerType == "outfits" or containerType == "body" then
			self:SetupAvatarFooter(footer, containerType)
		end
	end
end

function PhoneController:SetupAvatarFooter(footer, containerType)
	if not footer then return end

	local searchBar = footer:FindFirstChild("searchBar")
	if searchBar and searchBar:IsA("TextBox") then
		searchBar.Changed:Connect(function()
			State.avatar.currentSearch = searchBar.Text

			if containerType == "outfits" then
				local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
				if avatarGui then
					local outfitsContainer = avatarGui:FindFirstChild("outfitsContainer")
					if outfitsContainer then
						self:LoadOutfits(outfitsContainer)
					end
				end
			else
				local currentContainer = self:GetCurrentAvatarContainer()
				if currentContainer then
					self:PopulateAvatarItems(currentContainer, State.avatar.currentTab, State.avatar.currentSubTab)
				end
			end
		end)
	end
end

function PhoneController:SetupAvatarHeader(header, containerType)
	if not header then return end

	local headerButtons = {
		{name = "clothingText", tab = "clothing"},
		{name = "hatsText", tab = "hats"},
		{name = "outfitsText", tab = "outfits"},
		{name = "animationsText", tab = "animations"},
		{name = "facesText", tab = "faces"},
		{name = "bodyText", tab = "body"}
	}

	for _, buttonData in pairs(headerButtons) do
		local button = header:FindFirstChild(buttonData.name)
		if button and button:IsA("TextButton") then
			if not button.RichText then
				button.RichText = true
			end
			Utility.Preset.SetupButton(button, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					local currentTime = tick()
					if currentTime - State.avatar.headerDebounce < 0.15 then
						return
					end
					State.avatar.headerDebounce = currentTime
					self:SwitchAvatarTab(buttonData.tab)
				end
			})
		end
	end
end

function PhoneController:SwitchAvatarTab(tabName)
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local containers = {
		clothing = avatarGui:FindFirstChild("clothingContainer"),
		outfits = avatarGui:FindFirstChild("outfitsContainer"),
		animations = avatarGui:FindFirstChild("animationsContainer"),
		body = avatarGui:FindFirstChild("bodyContainer")
	}

	local tabToContainer = {
		clothing = "clothing",
		hats = "clothing",
		faces = "clothing",
		outfits = "outfits",
		animations = "animations",
		body = "body"
	}

	local targetContainerName = tabToContainer[tabName]
	if not targetContainerName then
		return
	end

	for name, container in pairs(containers) do
		if container then
			container.Visible = false
		end
	end

	local selectedContainer = containers[targetContainerName]
	if selectedContainer then
		selectedContainer.Visible = true

		if tabName == "body" then
			task.wait(0.1)
			self:SetupAvatarColorWheel()
		end
	end

	local buttonSelectionContainer = avatarGui:FindFirstChild("buttonSelectionContainer")
	if buttonSelectionContainer then
		buttonSelectionContainer.Visible = true
	end

	local itemHotbarContainer = avatarGui:FindFirstChild("itemHotbarContainer")
	if itemHotbarContainer then
		itemHotbarContainer.Visible = true
	end

	local animationsEquippedAllContainer = avatarGui:FindFirstChild("animationsEquippedAllContainer")
	if animationsEquippedAllContainer then
		animationsEquippedAllContainer.Visible = false
	end

	local bundleContainer = avatarGui:FindFirstChild("bundleContainer")
	if bundleContainer then
		bundleContainer.Visible = false
	end

	self.currentAvatarTab = tabName
	State.currentAvatarTab = tabName
	State.avatar.currentTab = tabName
	State.current_app = "avatar"
	self:UpdateTabButtonStyling(avatarGui, tabName)
	self:UpdateSubHeader(avatarGui, tabName)

	local defaultSubTab = "all"
	if tabName == "body" then
		defaultSubTab = "colors"
	end
	self:UpdateSubHeaderButtonStyling(avatarGui, tabName, defaultSubTab)

	local targetContainerName = tabToContainer[tabName]
	if targetContainerName then
		local currentContainer = containers[targetContainerName]
		if currentContainer then
			if tabName == "body" then
				local main = currentContainer:FindFirstChild("main")
				local main2 = currentContainer:FindFirstChild("main2")
				if main then
					main.Visible = true
				end
				if main2 then
					main2.Visible = false
				end
				State.currentAvatarSubTab = defaultSubTab
				State.avatar.currentSubTab = defaultSubTab
				self:SetupAvatarColorWheel()
			else
				local main = currentContainer:FindFirstChild("main")
				if main then
					State.currentAvatarSubTab = defaultSubTab
					State.avatar.currentSubTab = defaultSubTab
					self:PopulateAvatarItems(main, tabName, defaultSubTab)
				end
			end
		end
	end
end

function PhoneController:SwitchAvatarSubTab(subTabName)
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local currentContainer = nil
	local containers = {
		clothing = avatarGui:FindFirstChild("clothingContainer"),
		outfits = avatarGui:FindFirstChild("outfitsContainer"),
		animations = avatarGui:FindFirstChild("animationsContainer"),
		body = avatarGui:FindFirstChild("bodyContainer")
	}

	for name, container in pairs(containers) do
		if container and container.Visible then
			currentContainer = container
			break
		end
	end

	if not currentContainer then return end

	if State.currentAvatarTab == "body" then
		if subTabName == "colors" then
			local main = currentContainer:FindFirstChild("main")
			if main then
				main.Visible = true
				local main2 = currentContainer:FindFirstChild("main2")
				if main2 then
					main2.Visible = false
				end
				State.currentAvatarSubTab = subTabName
				State.avatar.currentSubTab = subTabName
				State.current_app = "avatar"
				self:SetupAvatarColorWheel()
			end
		elseif subTabName == "packages" then
			local main = currentContainer:FindFirstChild("main")
			if main then
				main.Visible = false
			end
			local main2 = currentContainer:FindFirstChild("main2")
			if main2 then
				main2.Visible = true
				State.currentAvatarSubTab = subTabName
				State.avatar.currentSubTab = subTabName
				State.current_app = "avatar"
				self:PopulateAvatarItems(main2, "body", subTabName)
			end
		end
	else
		local main = currentContainer:FindFirstChild("main")
		if not main then
			return
		end

		State.currentAvatarSubTab = subTabName
		State.avatar.currentSubTab = subTabName
		State.current_app = "avatar"
		self:PopulateAvatarItems(main, State.currentAvatarTab, subTabName)
	end
end

function PhoneController:PopulateAvatarItems(mainFrame, tabName, subTabName)
	if not mainFrame then
		return
	end

	State.avatar.currentPage = 1
	State.avatar.currentTab = tabName
	State.avatar.currentSubTab = subTabName
	State.avatar.hitLastPage = false
	State.avatar.scrollDebounce = false

	local searchParams = self:GetCatalogSearchParams(tabName, subTabName)
	if not searchParams then return end

	Controllers.Event:FireServer("Catalog.Search", searchParams, 1)
end

function PhoneController:GetCurrentAvatarContainer()
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return nil end

	local tabToContainer = {
		clothing = "clothingContainer",
		hats = "clothingContainer",
		faces = "clothingContainer",
		animations = "animationsContainer",
		body = "bodyContainer"
	}

	local containerName = tabToContainer[State.currentAvatarTab]

	if containerName then
		local container = avatarGui:FindFirstChild(containerName)
		if container then
			if State.currentAvatarTab == "body" and State.currentAvatarSubTab == "packages" then
				local main2 = container:FindFirstChild("main2")
				if main2 then
					return main2
				end
			else
				local main = container:FindFirstChild("main")
				if main then
					return main
				end
			end
		end
	end

	return nil
end

function PhoneController:GetCatalogSearchParams(tabName, subTabName)
	local searchParams = {}

	if State.avatar.currentSearch and State.avatar.currentSearch ~= "" and State.avatar.currentSearch ~= "Search" then
		searchParams.SearchKeyword = State.avatar.currentSearch
	end

	searchParams.IncludeOffSale = false

	if tabName == "clothing" then
		if subTabName == "all" then
			searchParams.AssetType = {Enum.AvatarAssetType.ShirtAccessory, Enum.AvatarAssetType.PantsAccessory, Enum.AvatarAssetType.JacketAccessory, Enum.AvatarAssetType.SweaterAccessory, Enum.AvatarAssetType.ShortsAccessory, Enum.AvatarAssetType.LeftShoeAccessory, Enum.AvatarAssetType.RightShoeAccessory, Enum.AvatarAssetType.DressSkirtAccessory, Enum.AvatarAssetType.EyebrowAccessory, Enum.AvatarAssetType.EyelashAccessory, Enum.AvatarAssetType.TShirtAccessory, Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "shirt" then
			searchParams.AssetType = {Enum.AvatarAssetType.ShirtAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "pants" then
			searchParams.AssetType = {Enum.AvatarAssetType.PantsAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "jackets" then
			searchParams.AssetType = {Enum.AvatarAssetType.JacketAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "classicShirts" then
			searchParams.AssetType = {Enum.AvatarAssetType.Shirt}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "classicPants" then
			searchParams.AssetType = {Enum.AvatarAssetType.Pants}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		end
	elseif tabName == "hats" then
		if subTabName == "all" then
			searchParams.AssetType = {Enum.AvatarAssetType.Hat, Enum.AvatarAssetType.HairAccessory, Enum.AvatarAssetType.FaceAccessory, Enum.AvatarAssetType.NeckAccessory, Enum.AvatarAssetType.ShoulderAccessory, Enum.AvatarAssetType.FrontAccessory, Enum.AvatarAssetType.BackAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "hats" then
			searchParams.AssetType = {Enum.AvatarAssetType.Hat}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "hair" then
			searchParams.AssetType = {Enum.AvatarAssetType.HairAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "neck" then
			searchParams.AssetType = {Enum.AvatarAssetType.NeckAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "shoulder" then
			searchParams.AssetType = {Enum.AvatarAssetType.ShoulderAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "back" then
			searchParams.AssetType = {Enum.AvatarAssetType.BackAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		end
	elseif tabName == "faces" then
		if subTabName == "all" then
			searchParams.AssetType = {Enum.AvatarAssetType.Face, Enum.AvatarAssetType.DynamicHead}
			searchParams.SortType = Enum.CatalogSortType.Bestselling
		elseif subTabName == "classic" then
			searchParams.AssetType = {Enum.AvatarAssetType.Face}
			searchParams.SortType = Enum.CatalogSortType.Bestselling
		elseif subTabName == "makeup" then
			searchParams.AssetType = {Enum.AvatarAssetType.FaceAccessory}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
			searchParams.SearchKeyword = "makeup"
		elseif subTabName == "heads" then
			searchParams.AssetType = {Enum.AvatarAssetType.DynamicHead}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		end
	elseif tabName == "animations" then
		if subTabName == "all" then
			searchParams.AssetType = {Enum.AvatarAssetType.EmoteAnimation, Enum.AvatarAssetType.IdleAnimation, Enum.AvatarAssetType.WalkAnimation, Enum.AvatarAssetType.RunAnimation, Enum.AvatarAssetType.JumpAnimation, Enum.AvatarAssetType.FallAnimation, Enum.AvatarAssetType.ClimbAnimation, Enum.AvatarAssetType.SwimAnimation}
			searchParams.BundleType = {Enum.BundleType.Animations}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "emotes" then
			searchParams.AssetType = {Enum.AvatarAssetType.EmoteAnimation}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "bundles" then
			searchParams.BundleType = {Enum.BundleType.Animations}
		end
	elseif tabName == "body" then
		if subTabName == "packages" then
			searchParams.BundleType = {Enum.BundleType.BodyParts}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "all" then
			searchParams.AssetType = {Enum.AvatarAssetType.Head, Enum.AvatarAssetType.Torso}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "heads" then
			searchParams.AssetType = {Enum.AvatarAssetType.Head}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "torsos" then
			searchParams.AssetType = {Enum.AvatarAssetType.Torso}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "arms" then
			searchParams.AssetType = {Enum.AvatarAssetType.LeftArm, Enum.AvatarAssetType.RightArm}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		elseif subTabName == "legs" then
			searchParams.AssetType = {Enum.AvatarAssetType.LeftLeg, Enum.AvatarAssetType.RightLeg}
			searchParams.SortType = Enum.CatalogSortType.RecentlyCreated
		end
	end

	return searchParams
end

function PhoneController:RenderCatalogItems(mainFrame, results, tabName, subTabName)
	if not mainFrame or not results then 
		return 
	end

	local itemTemplate = mainFrame:FindFirstChild("itemTemplate")
	if not itemTemplate then 
		return 
	end

	itemTemplate.Visible = false

	if State.avatar.currentPage == 1 then
		for _, child in pairs(mainFrame:GetChildren()) do
			if child.Name:match("^itemSlot") and child ~= itemTemplate then
				child:Destroy()
			end
		end
	end

	if not results or #results == 0 then
		State.avatar.hitLastPage = true
		return
	end

	State.avatar.hitLastPage = false

	for i, catalogItem in pairs(results) do
		local itemSlot = itemTemplate:Clone()
		itemSlot.Name = "itemSlot" .. (State.avatar.currentPage - 1) * 20 + i
		itemSlot.Parent = mainFrame

		local assetId = catalogItem.Id or catalogItem.id
		if assetId then
			if catalogItem.itemType == "Bundle" or (tabName == "animations" and subTabName == "bundles") or (tabName == "body" and subTabName == "packages") then
				local imageUrl = "rbxthumb://type=BundleThumbnail&id=" .. assetId .. "&w=420&h=420"
				itemSlot.Image = imageUrl
				itemSlot.BackgroundTransparency = 1
				itemSlot.ImageTransparency = 0
			else
				local imageUrl = "rbxthumb://type=Asset&id=" .. assetId .. "&w=420&h=420"
				itemSlot.Image = imageUrl
				itemSlot.BackgroundTransparency = 1
				itemSlot.ImageTransparency = 0
			end
		end

		Utility.Preset.SetupButton(itemSlot, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				local currentTime = tick()
				if currentTime - State.avatar.itemSelectionDebounce < 0.15 then
					return
				end
				State.avatar.itemSelectionDebounce = currentTime
				self:EquipCatalogItem(catalogItem, tabName, subTabName)
			end
		})

		local itemNameLabel = itemSlot:FindFirstChild("ItemNameLabel")
		if itemNameLabel then
			if catalogItem.Name then
				itemNameLabel.Text = catalogItem.Name
			elseif catalogItem.itemType == "Bundle" then
				itemNameLabel.Text = "Bundle " .. assetId
			end
		end

		local priceLabel = itemSlot:FindFirstChild("PriceLabel")
		if priceLabel then
			if catalogItem.PriceStatus == "Free" or catalogItem.PriceInRobux == 0 then
				priceLabel.Text = "Free"
			else
				priceLabel.Text = "R$" .. (catalogItem.PriceInRobux or 0)
			end
		end

		itemSlot.Visible = true
	end

	mainFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y

	if State.avatar.currentPage == 1 then
		mainFrame.CanvasPosition = Vector2.new(0, 0)
	end

	self:SetupInfiniteScroll(mainFrame)
end

function PhoneController:SetupInfiniteScroll(mainFrame)
	if not mainFrame then return end

	if State.avatar.scrollDebounce then return end

	if not mainFrame then return end

	if not State.avatar.scrollConnection or not State.avatar.scrollConnection.Connected then
		if State.avatar.scrollConnection then
			State.avatar.scrollConnection:Disconnect()
		end

		State.avatar.scrollConnection = mainFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if State.avatar.hitLastPage then
				return
			end

			if not State.avatar.currentPage or State.avatar.currentPage < 1 then
				return
			end

			if mainFrame.CanvasPosition.Y <= 0 then
				return
			end

			if mainFrame.CanvasPosition.Y >= mainFrame.CanvasSize.Y.Offset - (mainFrame.AbsoluteSize.Y * 0.8) then
				if State.avatar.scrollDebounce then
					return
				end
				State.avatar.scrollDebounce = true
				State.avatar.currentPage = State.avatar.currentPage + 1
				self:LoadMoreItems()
				task.wait(1)
				State.avatar.scrollDebounce = false
			end
		end)

		table.insert(State.phone.resize_connections, State.avatar.scrollConnection)
	end
end

function PhoneController:LoadMoreItems()
	local searchParams = self:GetCatalogSearchParams(State.avatar.currentTab, State.avatar.currentSubTab)
	if not searchParams then return end

	if State.avatar.currentSearch and State.avatar.currentSearch ~= "" then
		searchParams.SearchKeyword = State.avatar.currentSearch
	end

	Controllers.Event:FireServer("Catalog.Search", searchParams, State.avatar.currentPage)
end

function PhoneController:SetupAvatarSearch(avatarGui)
	if not avatarGui then return end

	local containers = {
		avatarGui:FindFirstChild("clothingContainer"),
		avatarGui:FindFirstChild("outfitsContainer"),
		avatarGui:FindFirstChild("animationsContainer"),
		avatarGui:FindFirstChild("bodyContainer")
	}

	for _, container in pairs(containers) do
		if container then
			local footer = container:FindFirstChild("footer")
			if footer then
				local searchBox = footer:FindFirstChild("searchBar")
				if searchBox then
					self:SetupSearchBox(searchBox)
				end

				local codeID = footer:FindFirstChild("codeID")
				if codeID then
					self:SetupCodeRedemption(codeID)
				end
			end
		end
	end
end

function PhoneController:SetupCodeRedemption(codeID)
	codeID.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			local code = codeID.Text
			if code and code ~= "" then
				local assetId = tonumber(code)
				if assetId then
					Controllers.Event:FireServer("Catalog.Equip", {
						assetId = assetId,
						tabName = "clothing",
						subTabName = "all",
						itemName = "",
						itemType = "",
						assetType = nil
					})

					self:WaitForAvatarUpdate(assetId, nil)
				else
					warn("Invalid asset ID:", code)
				end
				codeID.Text = ""
			end
		end
	end)
end

function PhoneController:SetupSearchBox(searchBox)
	local searchDebounce = false

	searchBox.Changed:Connect(function(property)
		if property == "Text" then
			if searchDebounce then return end
			searchDebounce = true

			task.delay(0.5, function()
				local searchText = searchBox.Text
				if State.avatar.currentSearch == searchText then
					searchDebounce = false
					return
				end

				State.avatar.currentSearch = searchText
				State.avatar.currentPage = 1
				State.avatar.hitLastPage = false

				local currentContainer = self:GetCurrentAvatarContainer()
				if currentContainer then
					self:ClearAvatarItems(currentContainer)
					self:PopulateAvatarItems(currentContainer, State.avatar.currentTab, State.avatar.currentSubTab)
				end

				searchDebounce = false
			end)
		end
	end)
end

function PhoneController:ClearAvatarItems(mainFrame)
	if not mainFrame then return end

	for _, child in pairs(mainFrame:GetChildren()) do
		if child.Name:match("^itemSlot") and child.Name ~= "itemTemplate" then
			child:Destroy()
		end
	end
end

function PhoneController:IsLayeredClothing(assetType)
	return assetType == Enum.AccessoryType.Shirt or
		assetType == Enum.AccessoryType.Pants or
		assetType == Enum.AccessoryType.TShirt or
		assetType == Enum.AccessoryType.Jacket or
		assetType == Enum.AccessoryType.Sweater or
		assetType == Enum.AccessoryType.Shorts or
		assetType == Enum.AccessoryType.LeftShoe or
		assetType == Enum.AccessoryType.RightShoe or
		assetType == Enum.AccessoryType.DressSkirt or
		assetType == "ShirtAccessory" or
		assetType == "PantsAccessory" or
		assetType == "TShirtAccessory" or
		assetType == "JacketAccessory" or
		assetType == "SweaterAccessory" or
		assetType == "ShortsAccessory" or
		assetType == "LeftShoeAccessory" or
		assetType == "RightShoeAccessory" or
		assetType == "DressSkirtAccessory"
end

function PhoneController:EquipLayeredClothing(catalogItem, tabName, subTabName)
	local isEquipped = self:IsItemEquipped(catalogItem.Id, catalogItem.AssetType)

	if isEquipped then
		Controllers.Event:FireServer("Catalog.Unequip", {
			assetId = catalogItem.Id
		})
	else
		Controllers.Event:FireServer("Catalog.Equip", {
			assetId = catalogItem.Id,
			tabName = tabName,
			subTabName = subTabName,
			itemName = catalogItem.Name or "",
			itemType = catalogItem.Type or "",
			assetType = catalogItem.AssetType
		})
	end

	self:WaitForAvatarUpdate(catalogItem.Id, catalogItem.AssetType, isEquipped)
end

function PhoneController:IsItemEquipped(assetId, assetType)
	local character = Players.LocalPlayer.Character
	if not character then return false end

	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return false end

	local humanoidDescription = humanoid:GetAppliedDescription()
	if not humanoidDescription then return false end

	local accessoryType = self:GetAccessoryTypeFromAssetType(assetType)

	local function CheckAccessory(accessoryString)
		if not accessoryString or accessoryString == "" then
			return false
		end

		local assetIds = {}
		if type(accessoryString) == "string" then
			for id in string.gmatch(accessoryString, "%d+") do
				table.insert(assetIds, tonumber(id))
			end
		elseif type(accessoryString) == "number" and accessoryString > 0 then
			table.insert(assetIds, accessoryString)
		end

		for _, id in ipairs(assetIds) do
			if id == assetId then
				return true
			end
		end
		return false
	end

	local accessoryMap = {
		hair = "HairAccessory",
		HairAccessory = "HairAccessory",
		hat = "HatAccessory",
		Hat = "HatAccessory",
		face = {"FaceAccessory", "Face"},
		FaceAccessory = {"FaceAccessory", "Face"},
		neck = "NeckAccessory",
		NeckAccessory = "NeckAccessory",
		front = "FrontAccessory",
		FrontAccessory = "FrontAccessory",
		back = "BackAccessory",
		BackAccessory = "BackAccessory",
		waist = "WaistAccessory",
		WaistAccessory = "WaistAccessory"
	}

	local layeredTypes = {
		shoulder = true, ShoulderAccessory = true,
		shirt = true, pants = true, tshirt = true, jacket = true, sweater = true,
		shorts = true, leftshoe = true, rightshoe = true, dressskirt = true
	}

	local mapped = accessoryMap[accessoryType]
	if mapped then
		if type(mapped) == "table" then
			for _, descKey in ipairs(mapped) do
				if CheckAccessory(humanoidDescription[descKey]) then
					return true
				end
			end
			return false
		else
			return CheckAccessory(humanoidDescription[mapped])
		end
	elseif layeredTypes[accessoryType] then
		local currentSpecifications = humanoidDescription:GetAccessories(false)
		for _, spec in ipairs(currentSpecifications) do
			if spec.AssetId == assetId then
				return true
			end
		end
	end

	return false
end

function PhoneController:EquipCatalogItem(catalogItem, tabName, subTabName)
	if not catalogItem then return end

	if tabName == "animations" then
		if catalogItem.AssetType == "EmoteAnimation" then
			Controllers.Event:FireServer("Catalog.Emote", {
				assetId = catalogItem.Id,
				emoteName = catalogItem.Name or "Emote" .. catalogItem.Id
			})
			return
		elseif catalogItem.itemType == "Bundle" or (tabName == "animations" and subTabName == "bundles") then
			Controllers.Event:FireServer("Catalog.Api", {
				bundleId = catalogItem.Id or catalogItem.BundleId
			})
			return
		else
			Controllers.Event:FireServer("Catalog.Animation", {
				assetId = catalogItem.Id
			})
			return
		end
	elseif tabName == "body" and (catalogItem.itemType == "Bundle" or subTabName == "packages") then
		Controllers.Event:FireServer("Catalog.Bundle", {
			bundleId = catalogItem.Id or catalogItem.BundleId
		})
		return
	end

	local isLayeredClothing = self:IsLayeredClothing(catalogItem.AssetType)
	local isClassicClothing = catalogItem.AssetType == "Shirt" or catalogItem.AssetType == Enum.AvatarAssetType.Shirt or
		catalogItem.AssetType == "Pants" or catalogItem.AssetType == Enum.AvatarAssetType.Pants

	if isLayeredClothing then
		self:EquipLayeredClothing(catalogItem, tabName, subTabName)
	elseif isClassicClothing then
		local isEquipped = self:IsItemEquipped(catalogItem.Id, catalogItem.AssetType)

		if isEquipped then
			Controllers.Event:FireServer("Catalog.Unequip", {
				assetId = catalogItem.Id
			})
			self:WaitForAvatarUpdate(catalogItem.Id, catalogItem.AssetType, true)
		else
			local character = Players.LocalPlayer.Character
			if character then
				local humanoid = character:FindFirstChild("Humanoid")
				if humanoid then
					local humanoidDescription = humanoid:GetAppliedDescription()
					if humanoidDescription then
						local existingId = nil
						if catalogItem.AssetType == "Shirt" or catalogItem.AssetType == Enum.AvatarAssetType.Shirt then
							existingId = humanoidDescription.Shirt
						elseif catalogItem.AssetType == "Pants" or catalogItem.AssetType == Enum.AvatarAssetType.Pants then
							existingId = humanoidDescription.Pants
						end

						if existingId and existingId > 0 then
							Controllers.Event:FireServer("Catalog.Unequip", {
								assetId = existingId
							})
							task.wait(0.1)
						end
					end
				end
			end

			Controllers.Event:FireServer("Catalog.Equip", {
				assetId = catalogItem.Id,
				tabName = tabName,
				subTabName = subTabName,
				itemName = catalogItem.Name or "",
				itemType = catalogItem.Type or "",
				assetType = catalogItem.AssetType
			})
			self:WaitForAvatarUpdate(catalogItem.Id, catalogItem.AssetType)
		end
	else
		local isEquipped = self:IsItemEquipped(catalogItem.Id, catalogItem.AssetType)

		if isEquipped then
			Controllers.Event:FireServer("Catalog.Unequip", {
				assetId = catalogItem.Id
			})
			self:WaitForAvatarUpdate(catalogItem.Id, catalogItem.AssetType, true)
		else
			Controllers.Event:FireServer("Catalog.Equip", {
				assetId = catalogItem.Id,
				tabName = tabName,
				subTabName = subTabName,
				itemName = catalogItem.Name or "",
				itemType = catalogItem.Type or "",
				assetType = catalogItem.AssetType
			})
			self:WaitForAvatarUpdate(catalogItem.Id, catalogItem.AssetType)
		end
	end
end

function PhoneController:WaitForAvatarUpdate(assetId, assetType, isUnequip)
	if not State.avatarUpdateDebounce then
		State.avatarUpdateDebounce = {}
	end

	local key = assetId .. "_" .. assetType
	local currentTime = tick()

	if State.avatarUpdateDebounce[key] and (currentTime - State.avatarUpdateDebounce[key]) < 1 then
		return
	end

	State.avatarUpdateDebounce[key] = currentTime

	local character = Players.LocalPlayer.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end

	local accessoryType
	if type(assetType) == "string" then
		accessoryType = assetType
	else
		accessoryType = self:GetAccessoryTypeFromAssetType(assetType)
	end

	local maxAttempts = 30
	local attempts = 0


	local function checkForUpdate()
		attempts = attempts + 1
		local humanoidDescription = humanoid:GetAppliedDescription()
		if not humanoidDescription then return false end

		local function CheckAccessory(accessoryString)
			if not accessoryString or accessoryString == "" then
				return false
			end

			local assetIds = {}
			if type(accessoryString) == "string" then
				for id in string.gmatch(accessoryString, "%d+") do
					table.insert(assetIds, tonumber(id))
				end
			elseif type(accessoryString) == "number" and accessoryString > 0 then
				table.insert(assetIds, accessoryString)
			end



			for _, id in ipairs(assetIds) do
				if id == assetId then
					return true
				end
			end
			return false
		end
		local isEquipped = false

		local isEquipped = false
		if accessoryType == "hair" or accessoryType == "HairAccessory" then
			isEquipped = CheckAccessory(humanoidDescription.HairAccessory)
		elseif accessoryType == "hat" or accessoryType == "Hat" then
			isEquipped = CheckAccessory(humanoidDescription.HatAccessory)
		elseif accessoryType == "faceaccessory" or accessoryType == "FaceAccessory" then
			isEquipped = CheckAccessory(humanoidDescription.FaceAccessory)
		elseif accessoryType == "face" or accessoryType == "Face" then
			isEquipped = CheckAccessory(humanoidDescription.Face)
		elseif accessoryType == "neck" or accessoryType == "NeckAccessory" then
			isEquipped = CheckAccessory(humanoidDescription.NeckAccessory)
		elseif accessoryType == "front" or accessoryType == "FrontAccessory" then
			isEquipped = CheckAccessory(humanoidDescription.FrontAccessory)
		elseif accessoryType == "back" or accessoryType == "BackAccessory" then
			isEquipped = CheckAccessory(humanoidDescription.BackAccessory)
		elseif accessoryType == "waist" or accessoryType == "WaistAccessory" then
			isEquipped = CheckAccessory(humanoidDescription.WaistAccessory)
		elseif accessoryType == "shoulder" or accessoryType == "ShoulderAccessory" then
			isEquipped = CheckAccessory(humanoidDescription.ShouldersAccessory)
		elseif accessoryType == "shirt" then
			isEquipped = humanoidDescription.Shirt == assetId
		elseif accessoryType == "pants" then
			isEquipped = humanoidDescription.Pants == assetId
		elseif accessoryType == "tshirt" or accessoryType == "jacket" or accessoryType == "sweater" or accessoryType == "shorts" or
			accessoryType == "leftshoe" or accessoryType == "rightshoe" or accessoryType == "dressskirt" or
			accessoryType == "eyebrow" or accessoryType == "eyelash" or
			accessoryType == "ShirtAccessory" or accessoryType == "PantsAccessory" or accessoryType == "TShirtAccessory" or
			accessoryType == "JacketAccessory" or accessoryType == "SweaterAccessory" or accessoryType == "ShortsAccessory" or
			accessoryType == "LeftShoeAccessory" or accessoryType == "RightShoeAccessory" or accessoryType == "DressSkirtAccessory" or
			accessoryType == "EyebrowAccessory" or accessoryType == "EyelashAccessory" then
			local currentSpecifications = humanoidDescription:GetAccessories(false)
			for _, spec in ipairs(currentSpecifications) do
				if spec.AssetId == assetId then
					isEquipped = true
					break
				end
			end
		elseif accessoryType == "animation" then
			if humanoidDescription.IdleAnimation == assetId or
				humanoidDescription.WalkAnimation == assetId or
				humanoidDescription.RunAnimation == assetId or
				humanoidDescription.JumpAnimation == assetId or
				humanoidDescription.SwimAnimation == assetId or
				humanoidDescription.ClimbAnimation == assetId or
				humanoidDescription.FallAnimation == assetId then
				isEquipped = true
			end
		elseif accessoryType == "bodypart" then
			if humanoidDescription.Head == assetId or
				humanoidDescription.Torso == assetId or
				humanoidDescription.LeftArm == assetId or
				humanoidDescription.RightArm == assetId or
				humanoidDescription.LeftLeg == assetId or
				humanoidDescription.RightLeg == assetId then
				isEquipped = true
			end
		elseif accessoryType == "Shirt" then
			isEquipped = humanoidDescription.Shirt == assetId
		elseif accessoryType == "Pants" then
			isEquipped = humanoidDescription.Pants == assetId
		end

		local shouldUpdate = isUnequip and not isEquipped or not isUnequip and isEquipped

		if shouldUpdate then
			local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
			if avatarGui then
				local itemHotbarContainer = avatarGui:FindFirstChild("itemHotbarContainer")
				if itemHotbarContainer then
					self:PopulateAvatarItemHotbar(itemHotbarContainer)
				end
			end
			return true
		end

		if attempts >= maxAttempts then
			return true
		end

		return false
	end

	local function poll()
		if not checkForUpdate() then
			task.delay(0.1, poll)
		end
	end

	poll()
end

function PhoneController:UpdateButtonStyling(container, buttonName, isSelected, useUnderline)
	if not container then return end

	local selectedColor = Color3.fromRGB(70, 169, 248)
	local defaultColor = Color3.fromRGB(0, 0, 0)

	local button = container:FindFirstChild(buttonName)
	if button and button:IsA("TextButton") then
		button.TextColor3 = isSelected and selectedColor or defaultColor
		if useUnderline then
			if isSelected and not button.Text:match("^<u>.+</u>$") then
				button.Text = "<u>" .. button.Text:gsub("^<u>(.+)</u>$", "%1") .. "</u>"
			elseif not isSelected then
				button.Text = button.Text:gsub("^<u>(.+)</u>$", "%1")
			end
		end
	end
end

function PhoneController:UpdateTabButtonStyling(avatarGui, selectedTabName)
	if not avatarGui then return end

	local containers = {
		clothing = avatarGui:FindFirstChild("clothingContainer"),
		outfits = avatarGui:FindFirstChild("outfitsContainer"),
		animations = avatarGui:FindFirstChild("animationsContainer"),
		body = avatarGui:FindFirstChild("bodyContainer")
	}

	local tabToContainerMap = {
		clothing = "clothing",
		hats = "clothing",
		faces = "clothing",
		outfits = "outfits",
		animations = "animations",
		body = "body"
	}

	local headerButtons = {"clothingText", "hatsText", "outfitsText", "animationsText", "facesText", "bodyText"}

	for containerName, container in pairs(containers) do
		if container then
			local header = container:FindFirstChild("header")
			if header then
				for _, buttonName in pairs(headerButtons) do
					self:UpdateButtonStyling(header, buttonName, false, true)
				end
			end
		end
	end

	local targetContainerName = tabToContainerMap[selectedTabName]
	if targetContainerName then
		local targetContainer = containers[targetContainerName]
		if targetContainer then
			local header = targetContainer:FindFirstChild("header")
			if header then
				self:UpdateButtonStyling(header, selectedTabName .. "Text", true, true)
			end
		end
	end
end

function PhoneController:UpdateSubHeader(avatarGui, selectedTabName)
	if not avatarGui then return end

	local containers = {
		clothing = avatarGui:FindFirstChild("clothingContainer"),
		outfits = avatarGui:FindFirstChild("outfitsContainer"),
		animations = avatarGui:FindFirstChild("animationsContainer"),
		body = avatarGui:FindFirstChild("bodyContainer")
	}

	local tabToContainerMap = {
		clothing = "clothing",
		hats = "clothing",
		faces = "clothing",
		outfits = "outfits",
		animations = "animations",
		body = "body"
	}

	local targetContainerName = tabToContainerMap[selectedTabName]
	if not targetContainerName then return end

	local targetContainer = containers[targetContainerName]
	if not targetContainer then return end

	local subHeader = targetContainer:FindFirstChild("subHeader")
	if not subHeader then return end

	local subHeaderContent = {
		clothing = {
			{text = "All", tab = "all"},
			{text = "Shirts", tab = "shirt"},
			{text = "Pants", tab = "pants"},
			{text = "Jackets", tab = "jackets"},
			{text = "Classic Shirts", tab = "classicShirts"},
			{text = "Classic Pants", tab = "classicPants"}
		},
		hats = {
			{text = "All", tab = "all"},
			{text = "Hats", tab = "hats"},
			{text = "Hair", tab = "hair"},
			{text = "Neck", tab = "neck"},
			{text = "Shoulder", tab = "shoulder"},
			{text = "Back", tab = "back"}
		},
		faces = {
			{text = "All", tab = "all"},
			{text = "Classic", tab = "classic"},
			{text = "Makeup", tab = "makeup"}
		},
		outfits = {},
		animations = {
			{text = "All", tab = "all"},
			{text = "Bundles", tab = "bundles"},
			{text = "Emotes", tab = "emotes"}
		},
		body = {
			{text = "Colors", tab = "colors"},
			{text = "Packages", tab = "packages"}
		}
	}

	local content = subHeaderContent[selectedTabName]
	if not content then return end

	local textTemplate = subHeader:FindFirstChild("textTemplate")
	if not textTemplate then return end

	textTemplate.Visible = false

	for _, child in pairs(subHeader:GetChildren()) do
		if child.Name:match("^subButton%d+$") then
			child:Destroy()
		end
	end

	for i, item in pairs(content) do
		local button = textTemplate:Clone()
		button.Name = "subButton" .. i
		button.Text = item.text
		button.Visible = true

		if not button.RichText then
			button.RichText = true
		end

		Utility.Preset.SetupButton(button, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				local currentTime = tick()
				if currentTime - State.avatar.subHeaderDebounce < 0.15 then
					return
				end
				State.avatar.subHeaderDebounce = currentTime
				self:SwitchAvatarSubTab(item.tab)
				self:UpdateSubHeaderButtonStyling(avatarGui, selectedTabName, item.tab)
			end
		})

		button.Parent = subHeader
	end
end

function PhoneController:UpdateSubHeaderButtonStyling(avatarGui, selectedTabName, selectedSubTabName)
	if not avatarGui then return end

	local containers = {
		clothing = avatarGui:FindFirstChild("clothingContainer"),
		outfits = avatarGui:FindFirstChild("outfitsContainer"),
		animations = avatarGui:FindFirstChild("animationsContainer"),
		body = avatarGui:FindFirstChild("bodyContainer")
	}

	local tabToContainerMap = {
		clothing = "clothing",
		hats = "clothing",
		faces = "clothing",
		outfits = "outfits",
		animations = "animations",
		body = "body"
	}

	local targetContainerName = tabToContainerMap[selectedTabName]
	if not targetContainerName then return end

	local targetContainer = containers[targetContainerName]
	if not targetContainer then return end

	local subHeader = targetContainer:FindFirstChild("subHeader")
	if not subHeader then return end

	for _, child in pairs(subHeader:GetChildren()) do
		if child.Name:match("^subButton%d+$") and child:IsA("TextButton") then
			child.TextColor3 = Color3.fromRGB(0, 0, 0)
		end
	end

	if selectedSubTabName then
		local subHeaderContent = {
			clothing = {
				{text = "All", tab = "all"},
				{text = "Shirts", tab = "shirt"},
				{text = "Pants", tab = "pants"},
				{text = "Jackets", tab = "jackets"},
				{text = "Classic Shirts", tab = "classicShirts"},
				{text = "Classic Pants", tab = "classicPants"}
			},
			hats = {
				{text = "All", tab = "all"},
				{text = "Hats", tab = "hats"},
				{text = "Hair", tab = "hair"},
				{text = "Neck", tab = "neck"},
				{text = "Shoulder", tab = "shoulder"},
				{text = "Back", tab = "back"}
			},
			faces = {
				{text = "All", tab = "all"},
				{text = "Classic", tab = "classic"},
				{text = "Makeup", tab = "makeup"}
			},
			outfits = {
				{text = "All", tab = "all"},
				{text = "Outfits", tab = "outfits"}
			},
			animations = {
				{text = "All", tab = "all"},
				{text = "Bundles", tab = "bundles"},
				{text = "Emotes", tab = "emotes"}
			},
			body = {
				{text = "Colors", tab = "colors"},
				{text = "Packages", tab = "packages"}
			}
		}

		local content = subHeaderContent[selectedTabName]
		if content then
			for i, item in pairs(content) do
				if item.tab == selectedSubTabName then
					local button = subHeader:FindFirstChild("subButton" .. i)
					if button and button:IsA("TextButton") then
						button.TextColor3 = Color3.fromRGB(70, 169, 248)
					end
					break
				end
			end
		end
	end
end


function PhoneController:SetupAvatarItemHotbar(container)
	if not container then return end

	self:PopulateAvatarItemHotbar(container)
end

function PhoneController:PopulateAvatarItemHotbar(container)
	if not container then return end

	local itemSlotTemplate = container:FindFirstChild("itemSlot")
	if not itemSlotTemplate then return end

	itemSlotTemplate.Visible = false

	for _, child in pairs(container:GetChildren()) do
		if child.Name:match("^itemSlot%d+$") and child ~= itemSlotTemplate then
			child:Destroy()
		end
	end

	local character = Players.LocalPlayer.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end

	local humanoidDescription = humanoid:GetAppliedDescription()
	local equippedItems = {}
	if humanoidDescription then
		local function ParseAccessories(accessoryString, accessoryType)
			if not accessoryString or accessoryString == "" then return end

			local assetIds = {}
			if type(accessoryString) == "string" then
				for assetId in string.gmatch(accessoryString, "%d+") do
					table.insert(assetIds, tonumber(assetId))
				end
			elseif type(accessoryString) == "number" and accessoryString > 0 then
				table.insert(assetIds, accessoryString)
			end

			for i, assetId in ipairs(assetIds) do
				if assetId and assetId > 0 then
					table.insert(equippedItems, {type = accessoryType, assetId = assetId})
				end
			end
		end

		ParseAccessories(humanoidDescription.HatAccessory, "hat")
		ParseAccessories(humanoidDescription.HairAccessory, "hair")
		ParseAccessories(humanoidDescription.FaceAccessory, "faceaccessory")
		ParseAccessories(humanoidDescription.Face, "face")
		ParseAccessories(humanoidDescription.NeckAccessory, "neck")
		ParseAccessories(humanoidDescription.FrontAccessory, "front")
		ParseAccessories(humanoidDescription.BackAccessory, "back")
		ParseAccessories(humanoidDescription.WaistAccessory, "waist")
		ParseAccessories(humanoidDescription.ShouldersAccessory, "shoulder")

		if humanoidDescription.Shirt and humanoidDescription.Shirt > 0 then
			table.insert(equippedItems, {type = "shirt", assetId = humanoidDescription.Shirt})
		end

		if humanoidDescription.Pants and humanoidDescription.Pants > 0 then
			table.insert(equippedItems, {type = "pants", assetId = humanoidDescription.Pants})
		end

		local function ParseLayeredClothing()
			local currentSpecifications = humanoidDescription:GetAccessories(false)
			for _, spec in ipairs(currentSpecifications) do
				if spec.AssetId and spec.AssetId > 0 then
					local accessoryType
					if spec.AccessoryType == Enum.AccessoryType.Shirt then
						accessoryType = "shirt"
					elseif spec.AccessoryType == Enum.AccessoryType.Pants then
						accessoryType = "pants"
					elseif spec.AccessoryType == Enum.AccessoryType.TShirt then
						accessoryType = "tshirt"
					elseif spec.AccessoryType == Enum.AccessoryType.Jacket then
						accessoryType = "jacket"
					elseif spec.AccessoryType == Enum.AccessoryType.Sweater then
						accessoryType = "sweater"
					elseif spec.AccessoryType == Enum.AccessoryType.Shorts then
						accessoryType = "shorts"
					elseif spec.AccessoryType == Enum.AccessoryType.LeftShoe then
						accessoryType = "leftshoe"
					elseif spec.AccessoryType == Enum.AccessoryType.RightShoe then
						accessoryType = "rightshoe"
					elseif spec.AccessoryType == Enum.AccessoryType.DressSkirt then
						accessoryType = "dressskirt"
					elseif spec.AccessoryType == Enum.AccessoryType.Eyebrow then
						accessoryType = "eyebrow"
					elseif spec.AccessoryType == Enum.AccessoryType.Eyelash then
						accessoryType = "eyelash"
					elseif spec.AccessoryType == Enum.AccessoryType.Shoulder then
						accessoryType = "shoulder"
					else
						accessoryType = "unknown"
					end

					table.insert(equippedItems, {type = accessoryType, assetId = spec.AssetId})
				end
			end
		end

		ParseLayeredClothing()

		local function ParseAnimations()
			local animations = {
				{animation = humanoidDescription.IdleAnimation, type = "idle"},
				{animation = humanoidDescription.WalkAnimation, type = "walk"},
				{animation = humanoidDescription.RunAnimation, type = "run"},
				{animation = humanoidDescription.JumpAnimation, type = "jump"},
				{animation = humanoidDescription.SwimAnimation, type = "swim"},
				{animation = humanoidDescription.ClimbAnimation, type = "climb"},
				{animation = humanoidDescription.FallAnimation, type = "fall"}
			}

			for _, animData in ipairs(animations) do
				if animData.animation and animData.animation > 0 then
					table.insert(equippedItems, {type = "animation", assetId = animData.animation, animationType = animData.type})
				end
			end
		end

		local function ParseBodyParts()
			local bodyParts = {
				{part = humanoidDescription.Head, type = "head"},
				{part = humanoidDescription.Torso, type = "torso"},
				{part = humanoidDescription.LeftArm, type = "leftarm"},
				{part = humanoidDescription.RightArm, type = "rightarm"},
				{part = humanoidDescription.LeftLeg, type = "leftleg"},
				{part = humanoidDescription.RightLeg, type = "rightleg"}
			}

			for _, partData in ipairs(bodyParts) do
				if partData.part and partData.part > 0 then
					table.insert(equippedItems, {type = "bodypart", assetId = partData.part, bodyPartType = partData.type})
				end
			end
		end

		ParseAnimations()
		ParseBodyParts()
	end

	for i, itemData in ipairs(equippedItems) do
		local itemSlot = itemSlotTemplate:Clone()
		itemSlot.Name = "itemSlot" .. i
		itemSlot.Visible = true
		itemSlot.LayoutOrder = i
		itemSlot:SetAttribute("AccessoryType", itemData.type)
		itemSlot:SetAttribute("AssetId", itemData.assetId)
		itemSlot.Parent = container

		if itemSlot:IsA("ImageButton") then
			local itemSlotIcon = itemSlot:FindFirstChild("itemSlotIcon")
			if itemSlotIcon and itemData.assetId and itemData.assetId > 0 then
				local imageUrl = "rbxthumb://type=Asset&id=" .. itemData.assetId .. "&w=150&h=150"
				itemSlotIcon.Image = imageUrl
			end

			Utility.Preset.SetupButton(itemSlot, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:UnequipAvatarItem(itemData, itemSlot)
				end
			})
		end

		local closeButton = itemSlot:FindFirstChild("closeButton")
		if closeButton then
			Utility.Preset.SetupButton(closeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:UnequipAvatarItem(itemData, itemSlot)
				end
			})
		end
	end
end

function PhoneController:UnequipAvatarItem(itemData, itemSlot)
	if not itemData or not itemData.assetId then return end

	if itemData.type == "animation" then
		Controllers.Event:FireServer("Catalog.Animation", {
			assetId = itemData.assetId
		})
	elseif itemData.type == "bodypart" then
		Controllers.Event:FireServer("Catalog.Unequip", {
			assetId = itemData.assetId
		})
	else
		Controllers.Event:FireServer("Catalog.Unequip", {
			assetId = itemData.assetId
		})
	end

	self:WaitForAvatarUpdate(itemData.assetId, itemData.type, true)
end

function PhoneController:AddItemToHotbar(assetId, assetType)
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local itemHotbarContainer = avatarGui:FindFirstChild("itemHotbarContainer")
	if not itemHotbarContainer then return end

	local itemSlotTemplate = itemHotbarContainer:FindFirstChild("itemSlot")
	if not itemSlotTemplate then return end

	local accessoryType = self:GetAccessoryTypeFromAssetType(assetType)
	local limit = AVATAR_LIMITS[accessoryType] or 1

	local existingSlotsOfType = {}
	local hasAssetId = false

	for _, child in pairs(itemHotbarContainer:GetChildren()) do
		if child.Name:match("^itemSlot%d+$") and child:GetAttribute("AccessoryType") == accessoryType then
			table.insert(existingSlotsOfType, child)
			local childAssetId = child:GetAttribute("AssetId")
			if childAssetId and childAssetId == assetId then
				hasAssetId = true
			end
		end
	end

	if hasAssetId then
		return
	end

	if #existingSlotsOfType >= limit then
		return
	end

	local existingSlots = {}
	for _, child in pairs(itemHotbarContainer:GetChildren()) do
		if child.Name:match("^itemSlot%d+$") then
			table.insert(existingSlots, child)
		end
	end

	local newSlotNumber = #existingSlots + 1
	local itemSlot = itemSlotTemplate:Clone()
	itemSlot.Name = "itemSlot" .. newSlotNumber
	itemSlot.Visible = true
	itemSlot.LayoutOrder = newSlotNumber
	itemSlot:SetAttribute("AccessoryType", accessoryType)
	itemSlot:SetAttribute("AssetId", assetId)
	itemSlot.Parent = itemHotbarContainer

	if itemSlot:IsA("ImageButton") then
		local itemSlotIcon = itemSlot:FindFirstChild("itemSlotIcon")
		if itemSlotIcon and assetId and assetId > 0 then
			local imageUrl = "rbxthumb://type=Asset&id=" .. assetId .. "&w=150&h=150"
			itemSlotIcon.Image = imageUrl
		end

		local itemData = {
			type = self:GetAccessoryTypeFromAssetType(assetType),
			assetId = assetId
		}

		Utility.Preset.SetupButton(itemSlot, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:UnequipAvatarItem(itemData, itemSlot)
			end
		})
	end

	local closeButton = itemSlot:FindFirstChild("closeButton")
	if closeButton then
		local itemData = {
			type = self:GetAccessoryTypeFromAssetType(assetType),
			assetId = assetId
		}

		Utility.Preset.SetupButton(closeButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:UnequipAvatarItem(itemData, itemSlot)
			end
		})
	end
end

function PhoneController:GetAccessoryTypeFromAssetType(assetType)
	if type(assetType) == "string" then
		if assetType == "Hat" then
			return "hat"
		elseif assetType == "HairAccessory" then
			return "hair"
		elseif assetType == "FaceAccessory" then
			return "face"
		elseif assetType == "Face" then
			return "face"
		elseif assetType == "NeckAccessory" then
			return "neck"
		elseif assetType == "ShoulderAccessory" then
			return "shoulder"
		elseif assetType == "FrontAccessory" then
			return "front"
		elseif assetType == "BackAccessory" then
			return "back"
		elseif assetType == "WaistAccessory" then
			return "waist"
		elseif assetType == "Shirt" then
			return "shirt"
		elseif assetType == "Pants" then
			return "pants"
		elseif assetType == "TShirt" then
			return "tshirt"
		elseif assetType == "ShirtAccessory" then
			return "shirt"
		elseif assetType == "PantsAccessory" then
			return "pants"
		elseif assetType == "TShirtAccessory" then
			return "tshirt"
		elseif assetType == "JacketAccessory" then
			return "jacket"
		elseif assetType == "SweaterAccessory" then
			return "sweater"
		elseif assetType == "ShortsAccessory" then
			return "shorts"
		elseif assetType == "LeftShoeAccessory" then
			return "leftshoe"
		elseif assetType == "RightShoeAccessory" then
			return "rightshoe"
		elseif assetType == "DressSkirtAccessory" then
			return "dressskirt"
		elseif assetType == "EyebrowAccessory" then
			return "eyebrow"
		elseif assetType == "EyelashAccessory" then
			return "eyelash"
		else
			return "hat"
		end
	else
		if assetType == Enum.AvatarAssetType.Hat then
			return "hat"
		elseif assetType == Enum.AvatarAssetType.HairAccessory then
			return "hair"
		elseif assetType == Enum.AvatarAssetType.FaceAccessory then
			return "face"
		elseif assetType == Enum.AvatarAssetType.Face then
			return "face"
		elseif assetType == Enum.AvatarAssetType.NeckAccessory then
			return "neck"
		elseif assetType == Enum.AvatarAssetType.ShoulderAccessory then
			return "shoulder"
		elseif assetType == Enum.AvatarAssetType.FrontAccessory then
			return "front"
		elseif assetType == Enum.AvatarAssetType.BackAccessory then
			return "back"
		elseif assetType == Enum.AvatarAssetType.WaistAccessory then
			return "waist"
		elseif assetType == Enum.AvatarAssetType.Shirt then
			return "shirt"
		elseif assetType == Enum.AvatarAssetType.Pants then
			return "pants"
		elseif assetType == Enum.AvatarAssetType.TShirt then
			return "tshirt"
		elseif assetType == Enum.AvatarAssetType.ShirtAccessory then
			return "shirt"
		elseif assetType == Enum.AvatarAssetType.PantsAccessory then
			return "pants"
		elseif assetType == Enum.AvatarAssetType.TShirtAccessory then
			return "tshirt"
		elseif assetType == Enum.AvatarAssetType.JacketAccessory then
			return "jacket"
		elseif assetType == Enum.AvatarAssetType.SweaterAccessory then
			return "sweater"
		elseif assetType == Enum.AvatarAssetType.ShortsAccessory then
			return "shorts"
		elseif assetType == Enum.AvatarAssetType.LeftShoeAccessory then
			return "leftshoe"
		elseif assetType == Enum.AvatarAssetType.RightShoeAccessory then
			return "rightshoe"
		elseif assetType == Enum.AvatarAssetType.DressSkirtAccessory then
			return "dressskirt"
		elseif assetType == Enum.AvatarAssetType.EyebrowAccessory then
			return "eyebrow"
		elseif assetType == Enum.AvatarAssetType.EyelashAccessory then
			return "eyelash"
		else
			return "hat"
		end
	end
end

function PhoneController:RefreshAvatarItemHotbar()
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local itemHotbarContainer = avatarGui:FindFirstChild("itemHotbarContainer")
	if not itemHotbarContainer then return end

	for _, child in pairs(itemHotbarContainer:GetChildren()) do
		if child.Name:match("^itemSlot%d+$") then
			child:Destroy()
		end
	end

	self:PopulateAvatarItemHotbar(itemHotbarContainer)
end


function PhoneController:SetupAvatarColorWheel()
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local bodyContainer = avatarGui:FindFirstChild("bodyContainer")
	if not bodyContainer then return end

	local main = bodyContainer:FindFirstChild("main")
	if not main then return end

	local colorAdjustmentBase = main:FindFirstChild("colorAdjustmentBase")
	if not colorAdjustmentBase then return end

	local colorSelect = colorAdjustmentBase:FindFirstChild("colorSelect")
	local toneSelect = colorAdjustmentBase:FindFirstChild("toneSelect")

	if not colorSelect or not toneSelect then
		warn("colorSelect or toneSelect not found")
		return
	end

	local colorWheelImage = colorSelect:FindFirstChild("colorWheelImage")
	local selectCursor = colorWheelImage:FindFirstChild("selectCursor")
	local selector = toneSelect:FindFirstChild("selector")

	if not colorWheelImage or not selectCursor or not selector then
		warn("Color picker elements not found")
		return
	end

	local character = LocalPlayer.Character
	local currentColor = nil

	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			local currentDescription = humanoid:GetAppliedDescription()
			if currentDescription then
				currentColor = currentDescription.HeadColor
			end
		end
	end

	if not currentColor then
		currentColor = Color3.fromRGB(255, 255, 255)
	end

	State.avatarCurrentColor = currentColor
	local h, s, v = self:RGBToHSV(currentColor)

	selector.AnchorPoint = Vector2.new(0.5, 0.5)
	selector.Position = UDim2.new(0.5, 0, 1 - v, 0)

	local centerOfWheel = Vector2.new(
		colorWheelImage.AbsolutePosition.X + (colorWheelImage.AbsoluteSize.X/2),
		colorWheelImage.AbsolutePosition.Y + (colorWheelImage.AbsoluteSize.Y/2)
	)

	local wheelRadius = colorWheelImage.AbsoluteSize.X/2
	local angle = h * 2 * math.pi
	local distance = s * wheelRadius

	local cursorX = centerOfWheel.X + math.cos(angle) * distance
	local cursorY = centerOfWheel.Y - math.sin(angle) * distance

	local relativeX = cursorX - colorWheelImage.AbsolutePosition.X
	local relativeY = cursorY - colorWheelImage.AbsolutePosition.Y

	selectCursor.Position = UDim2.new(0, relativeX, 0, relativeY)

	local buttonDown = false
	local movingSlider = false

	local colorWheelConnection
	local inputChangedConnection
	local inputEndedConnection

	colorWheelConnection = colorWheelImage.MouseButton1Down:Connect(function()
		if State.currentAvatarTab ~= "body" or State.currentAvatarSubTab ~= "colors" then return end
		Utility.Sound.Play("UI.CLICK")
		buttonDown = true
	end)

	inputChangedConnection = UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		if State.currentAvatarTab ~= "body" or State.currentAvatarSubTab ~= "colors" then return end

		local mousePos = UserInputService:GetMouseLocation() - Vector2.new(0, game:GetService("GuiService"):GetGuiInset().Y)
		local centerOfWheel = Vector2.new(
			colorWheelImage.AbsolutePosition.X + (colorWheelImage.AbsoluteSize.X/2),
			colorWheelImage.AbsolutePosition.Y + (colorWheelImage.AbsoluteSize.Y/2)
		)
		local distanceFromWheel = (mousePos - centerOfWheel).Magnitude

		if distanceFromWheel <= colorWheelImage.AbsoluteSize.X/2 and (buttonDown or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then
			local relativeX = mousePos.X - colorWheelImage.AbsolutePosition.X
			local relativeY = mousePos.Y - colorWheelImage.AbsolutePosition.Y
			selectCursor.Position = UDim2.new(0, relativeX, 0, relativeY)

			local h = (math.pi - math.atan2(centerOfWheel.Y - mousePos.Y, centerOfWheel.X - mousePos.X)) / (math.pi * 2)
			local s = (mousePos - centerOfWheel).Magnitude / (colorWheelImage.AbsoluteSize.X/2)
			local currentH, currentS, currentV = self:RGBToHSV(State.avatarCurrentColor)

			local hsv = Color3.fromHSV(math.clamp(h, 0, 1), math.clamp(s, 0, 1), currentV)
			State.avatarCurrentColor = hsv
			self:UpdateAvatarSkinTone(hsv)
		elseif movingSlider then
			local normalizedY = math.clamp(
				(mousePos.Y - toneSelect.AbsolutePosition.Y) / toneSelect.AbsoluteSize.Y,
				0, 1)
			selector.Position = UDim2.new(0.5, 0, normalizedY, 0)

			local currentH, currentS, _ = self:RGBToHSV(State.avatarCurrentColor)
			local v = 1 - ((selector.AbsolutePosition.Y - toneSelect.AbsolutePosition.Y) / toneSelect.AbsoluteSize.Y)

			local hsv = Color3.fromHSV(currentH, currentS, math.clamp(v, 0, 1))
			State.avatarCurrentColor = hsv
			self:UpdateAvatarSkinTone(hsv)
		end
	end)

	inputEndedConnection = UserInputService.InputEnded:Connect(function(input, gameProcessed)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if State.currentAvatarTab ~= "body" or State.currentAvatarSubTab ~= "colors" then return end
		buttonDown = false
		movingSlider = false
	end)

	local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if State.currentAvatarTab ~= "body" or State.currentAvatarSubTab ~= "colors" then return end
			local mousePos = UserInputService:GetMouseLocation()
			local barPos = toneSelect.AbsolutePosition
			local barSize = toneSelect.AbsoluteSize

			if mousePos.X >= barPos.X and mousePos.X <= barPos.X + barSize.X and
				mousePos.Y >= barPos.Y and mousePos.Y <= barPos.Y + barSize.Y then
				movingSlider = true
			end
		end
	end)

	State.avatarColorPickerConnections = {
		colorWheelConnection,
		inputBeganConnection,
		inputChangedConnection,
		inputEndedConnection
	}

	self:SetupSkinToneButtons(main)
end

function PhoneController:UpdateColorWheelFromColor(color)
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local bodyContainer = avatarGui:FindFirstChild("bodyContainer")
	if not bodyContainer then return end

	local main = bodyContainer:FindFirstChild("main")
	if not main then return end

	local colorAdjustmentBase = main:FindFirstChild("colorAdjustmentBase")
	if not colorAdjustmentBase then return end

	local colorSelect = colorAdjustmentBase:FindFirstChild("colorSelect")
	local toneSelect = colorAdjustmentBase:FindFirstChild("toneSelect")

	if not colorSelect or not toneSelect then return end

	local colorWheelImage = colorSelect:FindFirstChild("colorWheelImage")
	local selectCursor = colorWheelImage:FindFirstChild("selectCursor")
	local selector = toneSelect:FindFirstChild("selector")

	if not colorWheelImage or not selectCursor or not selector then return end

	local h, s, v = self:RGBToHSV(color)

	local centerOfWheel = Vector2.new(
		colorWheelImage.AbsolutePosition.X + (colorWheelImage.AbsoluteSize.X/2),
		colorWheelImage.AbsolutePosition.Y + (colorWheelImage.AbsoluteSize.Y/2)
	)

	local wheelRadius = colorWheelImage.AbsoluteSize.X/2
	local angle = h * 2 * math.pi
	local distance = s * wheelRadius

	local cursorX = centerOfWheel.X + math.cos(angle) * distance
	local cursorY = centerOfWheel.Y - math.sin(angle) * distance

	local relativeX = cursorX - colorWheelImage.AbsolutePosition.X
	local relativeY = cursorY - colorWheelImage.AbsolutePosition.Y

	selectCursor.Position = UDim2.new(0, relativeX, 0, relativeY)
	selector.Position = UDim2.new(0.5, 0, 1 - v, 0)
end

function PhoneController:SetupSkinToneButtons(main)
	local scrollingFrame = main:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	for _, child in pairs(scrollingFrame:GetChildren()) do
		if child:IsA("ImageButton") and child.Name:match("^skinToneButton") then
			Utility.Preset.SetupButton(child, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					local backgroundColor = child.BackgroundColor3
					self:UpdateAvatarSkinTone(backgroundColor)
				end
			})
		end
	end
end

function PhoneController:SetupOutfitsContainer(container)
	if not container then return end

	local main = container:FindFirstChild("main")
	if not main then return end

	local createNewOutfitButton = main:FindFirstChild("createNewOutfitButton")
	if createNewOutfitButton then
		Utility.Preset.SetupButton(createNewOutfitButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:ShowCreateOutfitUI(container)
			end
		})
	end

	local main = container:FindFirstChild("main")
	if main then
		local createOutfitBase = main:FindFirstChild("createOutfitBase")
		if createOutfitBase then
			local scrollingFrame = createOutfitBase:FindFirstChild("ScrollingFrame")
			if scrollingFrame then
				local createOutfitSlots = scrollingFrame:FindFirstChild("createOutfitSlots")
				if createOutfitSlots then
					createOutfitSlots.Visible = false
				end

				local noOutfitsUI = scrollingFrame:FindFirstChild("noOutfitsUI")
				if noOutfitsUI then
					local noOutfitsBase = noOutfitsUI:FindFirstChild("noOutfitsBase")
					if noOutfitsBase then
						local createOutfitsBase = noOutfitsBase:FindFirstChild("createOutfitsBase")
						if createOutfitsBase then
							createOutfitsBase.Visible = false
						end
					end
				end
			end
		end
	end

	local createOutfitBase = main:FindFirstChild("createOutfitBase")
	if createOutfitBase then
		local scrollingFrame = createOutfitBase:FindFirstChild("ScrollingFrame")
		if scrollingFrame then
			local createOutfitSlots = scrollingFrame:FindFirstChild("createOutfitSlots")
			if createOutfitSlots then
				createOutfitSlots.Visible = false
			end
		end
	end

	self:LoadOutfits(container)
end

function PhoneController:ShowCreateOutfitUI(container)
	local main = container:FindFirstChild("main")
	if not main then return end

	local createOutfitBase = main:FindFirstChild("createOutfitBase")
	if not createOutfitBase then return end

	local scrollingFrame = createOutfitBase:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local noOutfitsUI = scrollingFrame:FindFirstChild("noOutfitsUI")
	if not noOutfitsUI then return end

	local noOutfitsBase = noOutfitsUI:FindFirstChild("noOutfitsBase")
	if not noOutfitsBase then return end

	local createOutfitsBase = noOutfitsBase:FindFirstChild("createOutfitsBase")
	if not createOutfitsBase then return end

	createOutfitsBase.Visible = true

	local closeButton = createOutfitsBase:FindFirstChild("closeButton")
	if closeButton then
		Utility.Preset.SetupButton(closeButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				createOutfitsBase.Visible = false
			end
		})
	end

	local main = createOutfitsBase:FindFirstChild("main")
	if not main then return end

	local createButton = main:FindFirstChild("createButton")
	local textBox = main:FindFirstChild("TextBox")

	if createButton and textBox then
		Utility.Preset.SetupButton(createButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				local outfitName = textBox.Text
				if outfitName and outfitName ~= "" then
					Controllers.Event:FireServer("Catalog.Outfit", {
						action = "save",
						name = outfitName
					})
					createOutfitsBase.Visible = false
					textBox.Text = ""
				end
			end
		})
	end
end

function PhoneController:LoadOutfits(container)
	local main = container:FindFirstChild("main")
	if not main then return end

	local createOutfitBase = main:FindFirstChild("createOutfitBase")
	if not createOutfitBase then return end

	local scrollingFrame = createOutfitBase:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local createOutfitSlots = scrollingFrame:FindFirstChild("createOutfitSlots")
	if not createOutfitSlots then return end

	Controllers.Event:FireServer("Catalog.Outfit", {
		action = "get"
	})
end

function PhoneController:OnOutfitSaved(outfitId, outfitName)
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local outfitsContainer = avatarGui:FindFirstChild("outfitsContainer")
	if not outfitsContainer then return end

	local main = outfitsContainer:FindFirstChild("main")
	if not main then return end

	local createOutfitBase = main:FindFirstChild("createOutfitBase")
	if not createOutfitBase then return end

	local scrollingFrame = createOutfitBase:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local createOutfitSlots = scrollingFrame:FindFirstChild("createOutfitSlots")
	if not createOutfitSlots then return end

	local newOutfit = {
		id = outfitId,
		name = outfitName,
		savedAt = os.time()
	}

	self:CreateOutfitSlot(scrollingFrame, outfitId, newOutfit, createOutfitSlots)
end

function PhoneController:OnOutfitLoaded(outfitId, outfitName)
	self:RefreshAvatarItemHotbar()
end

function PhoneController:OnOutfitDeleted(outfitId)
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local outfitsContainer = avatarGui:FindFirstChild("outfitsContainer")
	if not outfitsContainer then return end

	local main = outfitsContainer:FindFirstChild("main")
	if not main then return end

	local createOutfitBase = main:FindFirstChild("createOutfitBase")
	if not createOutfitBase then return end

	local scrollingFrame = createOutfitBase:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local outfitSlot = scrollingFrame:FindFirstChild("outfitSlot_" .. outfitId)
	if outfitSlot then
		outfitSlot:Destroy()
	end

	local remainingSlots = 0
	for _, child in pairs(scrollingFrame:GetChildren()) do
		if child:IsA("Frame") and child.Name:find("outfitSlot_") then
			remainingSlots = remainingSlots + 1
		end
	end

	local createOutfitSlots = scrollingFrame:FindFirstChild("createOutfitSlots")
	if createOutfitSlots then
		createOutfitSlots.Visible = false
	end
end

function PhoneController:OnOutfitsList(outfits)
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local outfitsContainer = avatarGui:FindFirstChild("outfitsContainer")
	if not outfitsContainer then return end

	self:RenderOutfits(outfitsContainer, outfits)
end

function PhoneController:RenderOutfits(container, outfits)
	local main = container:FindFirstChild("main")
	if not main then return end

	local createOutfitBase = main:FindFirstChild("createOutfitBase")
	if not createOutfitBase then return end

	local scrollingFrame = createOutfitBase:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local createOutfitSlots = scrollingFrame:FindFirstChild("createOutfitSlots")
	if not createOutfitSlots then return end

	for _, child in pairs(scrollingFrame:GetChildren()) do
		if child:IsA("Frame") and child.Name:find("outfitSlot_") then
			child:Destroy()
		end
	end

	task.wait()

	if not outfits or type(outfits) ~= "table" then
		createOutfitSlots.Visible = false
		return
	end

	local filteredOutfits = {}
	local searchTerm = State.avatar.currentSearch

	for outfitId, outfit in pairs(outfits) do
		local shouldShow = true

		if searchTerm and searchTerm ~= "" and searchTerm ~= "Search" then
			local searchLower = string.lower(searchTerm)
			local outfitNameLower = string.lower(outfit.name or "")
			shouldShow = string.find(outfitNameLower, searchLower, 1, true) ~= nil
		end

		if shouldShow then
			filteredOutfits[outfitId] = outfit
		end
	end

	for outfitId, outfit in pairs(filteredOutfits) do
		self:CreateOutfitSlot(scrollingFrame, outfitId, outfit, createOutfitSlots)
	end
end

function PhoneController:CreateOutfitSlot(parent, outfitId, outfit, template)
	if not template then
		return
	end

	local existingSlot = parent:FindFirstChild("outfitSlot_" .. outfitId)
	if existingSlot then
		existingSlot:Destroy()
	end

	local newSlot = template:Clone()
	newSlot.Name = "outfitSlot_" .. outfitId
	newSlot.Parent = parent
	newSlot.Visible = true

	Utility.Preset.SetupButton(newSlot, {
		sound = true,
		hover = true,
		press = true,
		onClick = function()
			Controllers.Event:FireServer("Catalog.Outfit", {
				action = "load",
				outfitId = outfitId
			})
		end
	})

	local slotNameText = newSlot:FindFirstChild("slotNameText")
	if slotNameText then
		slotNameText.Text = outfit.name or "Unnamed Outfit"
	end

	local iconBase = newSlot:FindFirstChild("iconBase")
	if iconBase then
		local saveIcon = iconBase:FindFirstChild("saveIcon")
		local deleteIcon = iconBase:FindFirstChild("deleteIcon")

		if saveIcon then
			Utility.Preset.SetupButton(saveIcon, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:ShowConfirmation(CONFIRMATION_TYPES.OVERWRITE_OUTFIT, {
						outfitId = outfitId,
						outfitName = outfit.name
					})
				end
			})
		end

		if deleteIcon then
			Utility.Preset.SetupButton(deleteIcon, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:ShowConfirmation(CONFIRMATION_TYPES.DELETE_OUTFIT, {
						outfitId = outfitId,
						outfitName = outfit.name
					})
				end
			})
		end
	end
end

function PhoneController:RGBToHSV(color)
	local r, g, b = color.R, color.G, color.B
	local max = math.max(r, g, b)
	local min = math.min(r, g, b)
	local delta = max - min

	local h, s, v = 0, 0, max

	if delta ~= 0 then
		s = delta / max

		if max == r then
			h = (g - b) / delta
		elseif max == g then
			h = 2 + (b - r) / delta
		else
			h = 4 + (r - g) / delta
		end

		h = h / 6
		if h < 0 then
			h = h + 1
		end
	end

	return h, s, v
end

function PhoneController:HSVToRGB(h, s, v)
	local r, g, b = 0, 0, 0

	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p = v * (1 - s)
	local q = v * (1 - f * s)
	local t = v * (1 - (1 - f) * s)

	i = i % 6

	if i == 0 then
		r, g, b = v, t, p
	elseif i == 1 then
		r, g, b = q, v, p
	elseif i == 2 then
		r, g, b = p, v, t
	elseif i == 3 then
		r, g, b = p, q, v
	elseif i == 4 then
		r, g, b = t, p, v
	elseif i == 5 then
		r, g, b = v, p, q
	end

	return Color3.new(r, g, b)
end

function PhoneController:UpdateAvatarSkinTone(color)
	Controllers.Event:FireServer("Catalog.Skin", {
		color = color
	})

	self:UpdateColorWheelFromColor(color)
end

--[[ Housing Functions ]]
function PhoneController:OpenHousing()
	if State.housing.owns_property then
		local houseControlsContainer = State.ui.gui:FindFirstChild("houseControlsContainer")
		if houseControlsContainer then
			houseControlsContainer.Visible = true
			self:SetupHouseControls(houseControlsContainer)
		end

		local propertiesContainer = State.ui.containers.properties
		if propertiesContainer then
			propertiesContainer.Visible = false
		end

		local houseSelectionContainer = State.ui.gui:FindFirstChild("houseSelectionContainer")
		if houseSelectionContainer then
			houseSelectionContainer.Visible = false
		end
	else
		self:OpenProperties()
	end
end

function PhoneController:OpenProperties()
	local propertiesContainer = State.ui.containers.properties
	if propertiesContainer then
		propertiesContainer.Visible = true
		State.phone.current_app = "housing"
		self:PopulateProperties(propertiesContainer)
	end

	self:ResetCamera()
end

function PhoneController:ShowPlot()
	local plotGui = PlayerGui:FindFirstChild("PlotGui")
	if plotGui then
		plotGui.Enabled = true
		self:ClosePhone()

		Controllers.Event:FireServer("House.Get", { type = "plots" })
		Controllers.Event:FireServer("House.Get", { type = "plotCameras" })

		self:SetupPlotGui(plotGui)
	end
end

function PhoneController:SetupPlotGui(plotGui)
	if not plotGui then return end

	local container = plotGui:FindFirstChild("container")
	if not container then return end

	local camera = workspace.CurrentCamera
	if camera then
		Utility.Camera.Lock(camera)
	end

	self:UpdateDisplay(plotGui)

	if State.housing.plot_cameras and #State.housing.plot_cameras > 0 then
		self:UpdatePlotCamera(false)
	end

	local teleportButton = container:FindFirstChild("teleportButton")
	if teleportButton then
		Utility.Preset.SetupButton(teleportButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				if not State.housing.available_plots or #State.housing.available_plots == 0 then return end

				local currentPlot = State.housing.available_plots[State.housing.current_plot_index]
				if currentPlot then
					Controllers.Event:FireServer("House.Teleport", { plotId = currentPlot.id })
				end
				plotGui.Enabled = false

				local camera = workspace.CurrentCamera
				if camera then
					Utility.Camera.Unlock(camera)
				end
			end
		})
	end

	local leftButton = container:FindFirstChild("leftButton")
	if leftButton then
		Utility.Preset.SetupButton(leftButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:NavigatePlot(plotGui, -1)
			end
		})
	end

	local rightButton = container:FindFirstChild("rightButton")
	if rightButton then
		Utility.Preset.SetupButton(rightButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:NavigatePlot(plotGui, 1)
			end
		})
	end

	local cancelButton = plotGui:FindFirstChild("cancelButton")
	if cancelButton then
		Utility.Preset.SetupButton(cancelButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				plotGui.Enabled = false

				local camera = workspace.CurrentCamera
				if camera then
					Utility.Camera.Unlock(camera)
				end

				Controllers.Event:FireServer("House.Cancel")
			end
		})
	end
end

function PhoneController:NavigatePlot(plotGui, direction)
	if not State.housing.available_plots or #State.housing.available_plots == 0 then return end

	local currentTime = tick()
	if currentTime - State.housing.camera_debounce < 0.2 then
		return
	end
	State.housing.camera_debounce = currentTime

	State.housing.current_plot_index = State.housing.current_plot_index + direction

	if State.housing.current_plot_index < 1 then
		State.housing.current_plot_index = #State.housing.available_plots
	elseif State.housing.current_plot_index > #State.housing.available_plots then
		State.housing.current_plot_index = 1
	end

	local currentPlot = State.housing.available_plots[State.housing.current_plot_index]
	if currentPlot then
		Controllers.Event:FireServer("House.Teleport", { plotId = currentPlot.id })
	end

	self:UpdateDisplay(plotGui)
	self:UpdatePlotCamera(true)
end

function PhoneController:UpdateDisplay(plotGui)
	if not plotGui then return end

	local container = plotGui:FindFirstChild("container")
	if not container then return end

	if not State.housing.available_plots or #State.housing.available_plots == 0 then
		return
	end

	local currentPlot = State.housing.available_plots[State.housing.current_plot_index]
	if not currentPlot then return end

	local leftButton = container:FindFirstChild("leftButton")
	local rightButton = container:FindFirstChild("rightButton")

	if leftButton then
		leftButton.Visible = #State.housing.available_plots > 1
	end

	if rightButton then
		rightButton.Visible = #State.housing.available_plots > 1
	end
end

function PhoneController:UpdatePlotCamera(shouldTween)
	if not State.housing.available_plots or #State.housing.available_plots == 0 then return end

	local currentPlot = State.housing.available_plots[State.housing.current_plot_index]
	if not currentPlot or not State.housing.plot_cameras then return end

	for _, camera in pairs(State.housing.plot_cameras) do
		local plotNumber = currentPlot.id:match("Plot(%d+)") or currentPlot.id:match("(%d+)")
		if camera.plotId == plotNumber then
			local cameraObj = workspace.CurrentCamera
			if cameraObj then
				local plotModel = workspace.Instances.Plots:FindFirstChild(currentPlot.id)
				if plotModel then
					local player = game.Players.LocalPlayer
					player:RequestStreamAroundAsync(camera.position, 200)
				end

				local plotPart = plotModel and plotModel:FindFirstChild("PLOT" .. plotNumber)
				if not plotPart then
					local entrancePart = workspace.Instances.Plots.Nodes:FindFirstChild("EntrancePlot" .. plotNumber)
					if not entrancePart then
						warn("No plot part or entrance part found for plot:", currentPlot.id)
						return
					end
					plotPart = entrancePart
				end
				local lookTarget = plotPart.Position

				local targetCFrame = CFrame.lookAt(camera.position, lookTarget)

				if State.phone.current_app == "houseSelection" then
					Utility.Camera.Lock(cameraObj)
				end

				if shouldTween then
					local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					local tween = game:GetService("TweenService"):Create(cameraObj, tweenInfo, {
						CFrame = targetCFrame
					})
					tween:Play()
				else
					cameraObj.CFrame = targetCFrame
				end
			end
			break
		end
	end
end

function PhoneController:PopulateProperties(container)
	if not container then return end

	local content = container:FindFirstChild("ScrollingFrame")
	if not content then return end

	local dormButton = content:FindFirstChild("dormButton")
	if dormButton then
		Utility.Preset.SetupButton(dormButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				Controllers.Event:FireServer("House.Select", { propertyType = "apartment" })
			end
		})
	end

	local houseButton = content:FindFirstChild("houseButton")
	if houseButton then
		Utility.Preset.SetupButton(houseButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				Controllers.Event:FireServer("House.Select", { propertyType = "house" })
			end
		})
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:SetupHouseSelection(container)
	if not container then return end

	local content = container:FindFirstChild("ScrollingFrame")
	if not content then return end

	for _, child in pairs(content:GetChildren()) do
		if child:IsA("GuiButton") and child.Name:match("Button$") then
			local buttonName = child.Name
			Utility.Preset.SetupButton(child, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					local houseName = buttonName:gsub("Button", "")
					houseName = houseName:gsub("([a-z])([A-Z])", "%1 %2")
					houseName = houseName:gsub("^%l", string.upper)
					self:ShowConfirmation(CONFIRMATION_TYPES.SELECT_HOUSE, {
						houseId = buttonName,
						houseName = houseName
					})
				end
			})
		end
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:OpenHouseControls()
	local houseControlsContainer = State.ui.gui:FindFirstChild("houseControlsContainer")
	if houseControlsContainer then
		houseControlsContainer.Visible = true
		State.phone.current_app = "houseControls"
		self:SetupHouseControls(houseControlsContainer)
	end
end

function PhoneController:ShowHouseControls()
	local houseControlsContainer = State.ui.gui:FindFirstChild("houseControlsContainer")
	if houseControlsContainer and houseControlsContainer:IsA("GuiObject") then
		local orig = State.ui.original_positions["houseControlsContainer"]
		local origSize = State.ui.original_positions["houseControlsContainerSize"]

		if orig and origSize then
			local originalSize = origSize
			local originalPosition = orig

			houseControlsContainer.Size = originalSize
			houseControlsContainer.Position = UDim2.new(originalPosition.X.Scale, originalPosition.X.Offset, 1.5, 0)
			houseControlsContainer.ZIndex = 2
			houseControlsContainer.Visible = true

			local tween = Utility.Controller.To(houseControlsContainer, {
				Position = originalPosition
			}, {
				duration = 0.25,
				easingStyle = Utility.Controller.Easing.Quad,
				easingDirection = Utility.Controller.Easing.Out,
				onComplete = function()
					self:HideOtherHousingContainers()
					self:SetupHouseControls(houseControlsContainer)
				end
			})

			table.insert(State.phone.active_tweens, tween)
		else
			houseControlsContainer.Visible = true
			self:HideOtherHousingContainers()
			self:SetupHouseControls(houseControlsContainer)
		end
	end
end

function PhoneController:HideOtherHousingContainers()
	local propertiesContainer = State.ui.containers.properties
	if propertiesContainer then
		propertiesContainer.Visible = false
	end

	local houseSelectionContainer = State.ui.gui:FindFirstChild("houseSelectionContainer")
	if houseSelectionContainer then
		houseSelectionContainer.Visible = false
	end
end

function PhoneController:HideHouseControls()
	local houseControlsContainer = State.ui.gui:FindFirstChild("houseControlsContainer")
	if houseControlsContainer and houseControlsContainer:IsA("GuiObject") and houseControlsContainer.Visible then
		local orig = State.ui.original_positions["houseControlsContainer"]
		if orig then
			local originalSize = houseControlsContainer.Size
			local originalPosition = houseControlsContainer.Position
			local x = originalPosition.X
			local tween = Utility.Controller.To(houseControlsContainer, {
				Position = UDim2.new(x.Scale, x.Offset, 1.5, 0)
			}, {
				duration = 0.2,
				easingStyle = Utility.Controller.Easing.Quad,
				easingDirection = Utility.Controller.Easing.In,
				onComplete = function()
					houseControlsContainer.Visible = false
					houseControlsContainer.Position = originalPosition
					houseControlsContainer.Size = originalSize
				end
			})
			table.insert(State.phone.active_tweens, tween)
		else
			houseControlsContainer.Visible = false
		end
	end

	self:ResetCamera()
	self:ClosePlotGui()
end

function PhoneController:OpenHouseSelection()
	local houseSelectionContainer = State.ui.gui:FindFirstChild("houseSelectionContainer")
	if houseSelectionContainer then
		houseSelectionContainer.Visible = true
		State.phone.current_app = "houseSelection"
		self:SetupHouseSelection(houseSelectionContainer)
	end
end

function PhoneController:SetupHouseControls(container)
	if not container then return end

	local content = container:FindFirstChild("container")
	if not content then return end

	local lockButton = content:FindFirstChild("lockButton")
	if lockButton then
		Utility.Preset.SetupButton(lockButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				Controllers.Event:FireServer("House.Lock", { action = "toggle" })
			end
		})

		local lockIcon = lockButton:FindFirstChild("lockIcon")
		local lockText = lockButton:FindFirstChild("lockText")

		if State.housing.door_locked then
			if lockIcon then
				lockIcon.Image = "rbxassetid://116017226331113"
			end
			if lockText then
				lockText.Text = "Unlock"
			end
		else
			if lockIcon then
				lockIcon.Image = "rbxassetid://71615804561162"
			end
			if lockText then
				lockText.Text = "Lock"
			end
		end
	end

	local teleportButton = content:FindFirstChild("teleportButton")
	if teleportButton then
		Utility.Preset.SetupButton(teleportButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				local confirmationType = State.housing.property_type == "apartment" and
					CONFIRMATION_TYPES.TELEPORT_APARTMENT or CONFIRMATION_TYPES.TELEPORT_HOUSE
				self:ShowConfirmation(confirmationType)
			end
		})
	end

	local partyButton = content:FindFirstChild("partyButton")
	if partyButton then
		Utility.Preset.SetupButton(partyButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:ShowConfirmation(CONFIRMATION_TYPES.THROW_PARTY)
			end
		})
	end

	local garageButton = content:FindFirstChild("garageButton")
	if garageButton then
		garageButton.Visible = State.housing.property_type == "house"
		Utility.Preset.SetupButton(garageButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				Controllers.Event:FireServer("House.Garage", { action = "toggle" })
			end
		})
	end

	local roommatesButton = content:FindFirstChild("roommatesButton")
	if roommatesButton then
		Utility.Preset.SetupButton(roommatesButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:HideHouseControls()
				self:OpenRoommates()
			end
		})
	end

	local camerasButton = content:FindFirstChild("camerasButton")
	if camerasButton then
		Utility.Preset.SetupButton(camerasButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				Controllers.Event:FireServer("House.Camera", { action = "open" })
			end
		})
	end

	local moveButton = content:FindFirstChild("moveButton")
	if moveButton then
		Utility.Preset.SetupButton(moveButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				local confirmationType = State.housing.property_type == "apartment" and 
					CONFIRMATION_TYPES.SELL_APARTMENT or CONFIRMATION_TYPES.SELL_HOUSE
				self:ShowConfirmation(confirmationType)
			end
		})
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:UpdateLock()
	local houseControlsContainer = State.ui.gui:FindFirstChild("houseControlsContainer")
	if not houseControlsContainer then return end

	local content = houseControlsContainer:FindFirstChild("container")
	if not content then return end

	local lockButton = content:FindFirstChild("lockButton")
	if not lockButton then return end

	local lockIcon = lockButton:FindFirstChild("lockIcon")
	local lockText = lockButton:FindFirstChild("lockText")

	if State.housing.door_locked then
		if lockIcon then
			lockIcon.Image = "rbxassetid://116017226331113"
		end
		if lockText then
			lockText.Text = "Unlock"
		end
	else
		if lockIcon then
			lockIcon.Image = "rbxassetid://71615804561162"
		end
		if lockText then
			lockText.Text = "Lock"
		end
	end
end

function PhoneController:ShowParty(hostName, hostUserId)
	local partyGui = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("PartyGui")
	if not partyGui then return end

	local container = partyGui:FindFirstChild("container")
	if not container then return end

	if not State.notifications.original_party_position then
		State.notifications.original_party_position = container.Position
	end

	local originalPosition = State.notifications.original_party_position

	container.Position = UDim2.new(-0.5, 0, originalPosition.Y.Scale, originalPosition.Y.Offset)

	local headerFrame = container:FindFirstChild("header")
	if headerFrame then
		local partyInviteText = headerFrame:FindFirstChild("partyInviteText")
		if partyInviteText and partyInviteText:IsA("TextLabel") then
			partyInviteText.Text = "Party Invite"
		end
	end

	local mainFrame = container:FindFirstChild("main")
	if mainFrame then
		local throwPartyText = mainFrame:FindFirstChild("throwPartyText")
		if throwPartyText and throwPartyText:IsA("TextLabel") then
			throwPartyText.Text = string.format("You've been invited to @%s's party, would you like to go?", hostName)
		end
	end

	local buttonOptions = container:FindFirstChild("buttonOptions")
	if buttonOptions then
		buttonOptions.Visible = true
		local yesButton = buttonOptions:FindFirstChild("yesButton")
		if yesButton then
			Utility.Preset.SetupButton(yesButton, {
				onClick = function()
					Controllers.Event:FireServer("House.Party", {
						action = "accept",
						hostUserId = hostUserId
					})
					local currentPosition = container.Position
					Utility.Controller.Tween(container, {
						Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
					}, {
						duration = 0.3,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.In
					})
					task.delay(0.3, function()
						partyGui.Enabled = false
						container.Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
					end)
				end
			})
		end

		local noButton = buttonOptions:FindFirstChild("noButton")
		if noButton then
			Utility.Preset.SetupButton(noButton, {
				onClick = function()
					local currentPosition = container.Position
					Utility.Controller.Tween(container, {
						Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
					}, {
						duration = 0.3,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.In
					})
					task.delay(0.3, function()
						partyGui.Enabled = false
						container.Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
					end)
				end
			})
		end
	end

	partyGui.Enabled = true

	Utility.Controller.Tween(container, {
		Position = originalPosition
	}, {
		duration = 0.3,
		easingStyle = Enum.EasingStyle.Back,
		easingDirection = Enum.EasingDirection.Out
	})

	task.delay(15, function()
		if partyGui and partyGui.Enabled then
			local currentPosition = container.Position
			Utility.Controller.Tween(container, {
				Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
			}, {
				duration = 0.3,
				easingStyle = Enum.EasingStyle.Quad,
				easingDirection = Enum.EasingDirection.In
			})
			task.delay(0.3, function()
				if partyGui and partyGui.Enabled then
					partyGui.Enabled = false
					container.Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
				end
			end)
		end
	end)
end

function PhoneController:SlideNotification(title, message, showButtons)
	local currentTime = tick()
	local notificationKey = title .. "|" .. message
	local cooldownTime = 10

	if State.notifications.lastSlideNotification == notificationKey then
		local timeSinceLast = currentTime - State.notifications.lastSlideNotificationTime
		if timeSinceLast < cooldownTime then
			return
		end
	end

	State.notifications.lastSlideNotification = notificationKey
	State.notifications.lastSlideNotificationTime = currentTime

	local partyGui = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("PartyGui")
	if not partyGui then return end

	local container = partyGui:FindFirstChild("container")
	if not container then return end

	if not State.notifications.original_party_position then
		State.notifications.original_party_position = container.Position
	end

	local originalPosition = State.notifications.original_party_position

	container.Position = UDim2.new(-0.5, 0, originalPosition.Y.Scale, originalPosition.Y.Offset)

	local headerFrame = container:FindFirstChild("header")
	if headerFrame then
		local partyInviteText = headerFrame:FindFirstChild("partyInviteText")
		if partyInviteText and partyInviteText:IsA("TextLabel") then
			partyInviteText.Text = title
		end
	end

	local mainFrame = container:FindFirstChild("main")
	if mainFrame then
		local throwPartyText = mainFrame:FindFirstChild("throwPartyText")
		if throwPartyText and throwPartyText:IsA("TextLabel") then
			throwPartyText.Text = message
		end
	end

	local buttonOptions = container:FindFirstChild("buttonOptions")
	if buttonOptions then
		if showButtons then
			buttonOptions.Visible = true
		else
			buttonOptions.Visible = false
		end
	end

	partyGui.Enabled = true

	Utility.Controller.Tween(container, {
		Position = originalPosition
	}, {
		duration = 0.3,
		easingStyle = Enum.EasingStyle.Back,
		easingDirection = Enum.EasingDirection.Out
	})

	task.delay(10, function()
		if partyGui and partyGui.Enabled then
			local currentPosition = container.Position
			Utility.Controller.Tween(container, {
				Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
			}, {
				duration = 0.3,
				easingStyle = Enum.EasingStyle.Quad,
				easingDirection = Enum.EasingDirection.In
			})
			task.delay(0.3, function()
				if partyGui and partyGui.Enabled then
					partyGui.Enabled = false
					container.Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
				end
			end)
		end
	end)
end

--[[ Vehicle Functions ]]
function PhoneController:PopulateVehicles(container)
	if not container then return end

	local top = container:FindFirstChild("top")
	if top then
		local vehiclesText = top:FindFirstChild("vehiclesText")
		if vehiclesText and vehiclesText:IsA("TextLabel") then
			vehiclesText.Text = "Vehicles"
		end
	end

	local searchBar = container:FindFirstChild("searchBar")
	if searchBar and searchBar:IsA("TextBox") then
		searchBar.Changed:Connect(function()
			local scrollingFrame = container:FindFirstChild("ScrollingFrame")
			if scrollingFrame then
				local top = container:FindFirstChild("top")
				local sortByButton = top and top:FindFirstChild("sortByButton")
				local currentCategory = "All"

				if sortByButton then
					local allText = sortByButton:FindFirstChild("allText")
					if allText then
						currentCategory = allText.Text
					end
				end

				self:PopulateSlots(scrollingFrame, currentCategory, searchBar.Text, "vehicles")
			end
		end)
	end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if scrollingFrame then
		self:PopulateSlots(scrollingFrame, "All", "", "vehicles")
	end

	local sortByButton = top and top:FindFirstChild("sortByButton")
	if sortByButton then
		if State.phone.sort_vehicles then
			State.phone.sort_vehicles:Disconnect()
		end
		State.phone.sort_vehicles = sortByButton.MouseButton1Click:Connect(function()
			Utility.Sound.Play("UI.MOUSE_CLICK")
			self:ToggleOptions(container)
		end)
	end

	local sortByOptions = container:FindFirstChild("sortByOptions")
	if sortByOptions then
		sortByOptions.Visible = false
		if not State.phone.vehicles_setup then
			self:SetupOptions(sortByOptions, "vehicles")
			State.phone.vehicles_setup = true
		end
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

--[[ Emote Functions ]]
function PhoneController:PopulateEmotes(container)
	if not container then return end

	local top = container:FindFirstChild("top")
	if top then
		local emotesText = top:FindFirstChild("emotesText")
		if emotesText and emotesText:IsA("TextLabel") then
			emotesText.Text = "Emotes"
		end
	end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if scrollingFrame then
		if not State.phone.emotes_loaded then
			self:LoadEmotes(scrollingFrame)
			State.phone.emotes_loaded = true
		else
			for emoteKey, emoteInfo in pairs(State.phone.emotes_data) do
				if emoteInfo.button then
					emoteInfo.button.Visible = true
				end
			end
		end
	end

	local searchBar = container:FindFirstChild("searchBar")
	if searchBar and searchBar:IsA("TextBox") then
		searchBar.Changed:Connect(function()
			local currentTime = tick()
			if currentTime - State.phone.emote_search_debounce < 0.3 then
				return
			end
			State.phone.emote_search_debounce = currentTime

			local top = container:FindFirstChild("top")
			local sortByButton = top and top:FindFirstChild("sortByButton")
			local currentCategory = "All"

			if sortByButton then
				local allText = sortByButton:FindFirstChild("allText")
				if allText then
					currentCategory = allText.Text
				end
			end

			self:FilterEmotes(currentCategory, searchBar.Text)
		end)
	end

	local sortByButton = top and top:FindFirstChild("sortByButton")
	if sortByButton then
		if State.phone.sort_emotes then
			State.phone.sort_emotes:Disconnect()
		end
		State.phone.sort_emotes = sortByButton.MouseButton1Click:Connect(function()
			Utility.Sound.Play("UI.MOUSE_CLICK")
			self:ToggleOptions(container)
		end)
	end

	local sortByOptions = container:FindFirstChild("sortByOptions")
	if sortByOptions then
		sortByOptions.Visible = false
		if not State.phone.emotes_setup then
			self:SetupOptions(sortByOptions, "emotes")
			State.phone.emotes_setup = true
		end
	end

	local footer = container:FindFirstChild("footer")
	if footer then
		local homeButton = footer:FindFirstChild("homeButton")
		if homeButton then
			Utility.Preset.SetupButton(homeButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:GoHome()
				end
			})
		end
	end
end

function PhoneController:RenderEmotes(results)
	local container = State.ui.containers.emotes
	if not container then return end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local emoteTemplate = scrollingFrame:FindFirstChild("emoteButton")
	if not emoteTemplate then return end

	emoteTemplate.Visible = false

	local existingButtons = {}
	for _, child in pairs(scrollingFrame:GetChildren()) do
		if child:IsA("ImageButton") and child.Name:match("^emoteButton") and child ~= emoteTemplate then
			table.insert(existingButtons, child)
		end
	end

	local emoteCount = 0
	local maxEmotes = 20
	local usedButtons = {}

	for i, animationData in pairs(results) do
		if emoteCount >= maxEmotes then
			break
		end

		local emoteButton
		if existingButtons[emoteCount + 1] then
			emoteButton = existingButtons[emoteCount + 1]
			table.insert(usedButtons, emoteButton)
		else
			emoteButton = emoteTemplate:Clone()
			emoteButton.Name = "emoteButton" .. emoteCount
			emoteButton.Parent = scrollingFrame
		end

		local viewportFrame = emoteButton:FindFirstChild("ViewportFrame")
		local imageLabel = emoteButton:FindFirstChild("ImageLabel")

		if not imageLabel then
			imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = "ImageLabel"
			imageLabel.Size = UDim2.new(1, 0, 1, 0)
			imageLabel.Position = UDim2.new(0, 0, 0, 0)
			imageLabel.BackgroundTransparency = 1
			imageLabel.ImageTransparency = 0
			imageLabel.Parent = emoteButton
		end

		local assetId = animationData.Id
		imageLabel.Image = "rbxthumb://type=Asset&id=" .. assetId .. "&w=420&h=420$"
		imageLabel.Visible = true

		if viewportFrame then
			viewportFrame.Visible = false

			if not State.phone.emote_viewport_cache[assetId] then
				local function CreateCharacter(emoteId, viewportFrame)
					local worldModel = Instance.new("WorldModel")
					local emoteRig = game:GetService("ReplicatedStorage"):FindFirstChild("Assets"):FindFirstChild("Objects"):FindFirstChild("Rig")

					if not emoteRig then
						return nil
					end

					emoteRig = emoteRig:Clone()
					emoteRig.CFrame = emoteRig.CFrame * CFrame.Angles(0, math.rad(180), 0)
					emoteRig.Parent = worldModel
					worldModel.Parent = viewportFrame

					task.delay(0.1, function()
						local emoteAnim = Instance.new("Animation")
						emoteAnim.AnimationId = "rbxassetid://" .. emoteId
						emoteAnim.Parent = worldModel

						local humanoid = emoteRig:FindFirstChild("Humanoid")
						if humanoid then
							local animator = humanoid:FindFirstChild("Animator")
							if not animator then
								animator = Instance.new("Animator")
								animator.Parent = humanoid
							end
							local animTrack = animator:LoadAnimation(emoteAnim)
							animTrack.Looped = true
							animTrack:Play()

							task.delay(0.2, function()
								local playerCharacter = Players.LocalPlayer.Character
								if playerCharacter then
									local playerHumanoid = playerCharacter:FindFirstChild("Humanoid")
									if playerHumanoid then
										local humanoidDescription = playerHumanoid:FindFirstChildWhichIsA("HumanoidDescription")
										if humanoidDescription then
											local success = pcall(function()
												humanoid:ApplyDescription(humanoidDescription)
											end)
											if not success then
												warn("Failed to apply humanoid description")
											end
										end
									end
								end
							end)
						end
					end)

					return worldModel
				end

				local viewportCam = Instance.new("Camera")
				viewportCam.Parent = viewportFrame
				viewportFrame.CurrentCamera = viewportCam
				viewportFrame.BackgroundColor3 = Color3.new(0)

				local viewportWorldModel = CreateCharacter(assetId, viewportFrame)
				if viewportWorldModel then
					local viewportCharacterRoot = viewportWorldModel.Rig:FindFirstChild("HumanoidRootPart")

					if viewportCharacterRoot then
						viewportCam.CFrame = CFrame.lookAt(
							viewportCharacterRoot.Position + Vector3.new(0, 1, -5),
							viewportCharacterRoot.Position
						)
						local mouseEnterConnection
						local mouseLeaveConnection
						local updateConnection

						mouseEnterConnection = emoteButton.MouseEnter:Connect(function()
							if imageLabel and viewportFrame then
								imageLabel.Visible = false
								viewportFrame.Visible = true

								local rot = 0
								updateConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
									rot = (rot + dt * 0.5) % 360
									local cFrame = viewportCharacterRoot.CFrame
									local angle = CFrame.Angles(0, math.rad(rot), 0)
									viewportCam.CFrame = CFrame.lookAt(
										(cFrame * angle):ToWorldSpace(CFrame.new(0, 1, -5)).Position,
										viewportCharacterRoot.CFrame.Position
									)
								end)
							end
						end)

						mouseLeaveConnection = emoteButton.MouseLeave:Connect(function()
							if imageLabel and viewportFrame then
								viewportFrame.Visible = false
								imageLabel.Visible = true

								if updateConnection then
									updateConnection:Disconnect()
									updateConnection = nil
								end
							end
						end)

						emoteButton.AncestryChanged:Connect(function()
							if not emoteButton.Parent then
								if mouseEnterConnection then
									mouseEnterConnection:Disconnect()
								end
								if mouseLeaveConnection then
									mouseLeaveConnection:Disconnect()
								end
								if updateConnection then
									updateConnection:Disconnect()
								end
								if viewportWorldModel then
									viewportWorldModel:Destroy()
								end
							end
						end)

						State.phone.emote_viewport_cache[assetId] = {
							worldModel = viewportWorldModel,
							viewportCam = viewportCam,
							mouseEnterConnection = mouseEnterConnection,
							mouseLeaveConnection = mouseLeaveConnection
						}
					end
				end
			end
		end

		emoteButton.Visible = true
		emoteButton.MouseButton1Click:Connect(function()
			Utility.Sound.Play("UI.MOUSE_CLICK")

			local assetId = animationData.Id
			if assetId then
				Controllers.Event:FireServer("Market.Purchase", {
					purchaseType = "bundle",
					purchaseId = assetId
				})
			end
		end)

		emoteCount = emoteCount + 1
	end

	for _, button in pairs(existingButtons) do
		local isUsed = false
		for _, usedButton in pairs(usedButtons) do
			if button == usedButton then
				isUsed = true
				break
			end
		end
		if not isUsed then
			button:Destroy()
		end
	end

	emoteTemplate.Visible = false
end

function PhoneController:PlayEmote(emoteKey, emoteData)
	local character = LocalPlayer.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end

	local animator = humanoid:FindFirstChild("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	for _, track in pairs(animator:GetPlayingAnimationTracks()) do
		if track.Name == emoteKey then
			track:Stop()
			return
		end
	end

	local customEmotes = Modules.Animation.Assets.Animations.EMOTES
	for _, track in pairs(animator:GetPlayingAnimationTracks()) do
		if track.Name and track.Name ~= "" then
			for emoteKeyName, _ in pairs(customEmotes) do
				if track.Name == emoteKeyName then
					track:Stop()
					break
				end
			end
		end
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = emoteData.id

	local animTrack = animator:LoadAnimation(animation)
	if animTrack then
		animTrack.Priority = Enum.AnimationPriority.Action
		animTrack.Name = emoteKey
		animTrack.Looped = true
		animTrack:Play()
	end
end

function PhoneController:CreateEmote(emoteTemplate, emoteKey, emoteData, emoteCount)
	local emoteButton = emoteTemplate:Clone()
	emoteButton.Name = "emoteButton" .. emoteCount
	emoteButton.Parent = emoteTemplate.Parent
	emoteButton.Visible = true

	local imageLabel = emoteButton:FindFirstChild("ImageLabel")
	if imageLabel then
		imageLabel.Visible = false
	end

	local viewportFrame = emoteButton:FindFirstChild("ViewportFrame")
	if viewportFrame then
		viewportFrame.Visible = true
		viewportFrame.BackgroundColor3 = Color3.new(0)

		if not State.phone.emote_viewport_cache[emoteData.id] then
			local function CreateCharacter(emoteId, viewportFrame)
				local worldModel = Instance.new("WorldModel")
				local emoteRig = game:GetService("ReplicatedStorage"):FindFirstChild("Assets"):FindFirstChild("Objects"):FindFirstChild("Rig")

				if not emoteRig then
					return nil
				end

				emoteRig = emoteRig:Clone()
				emoteRig.Parent = worldModel
				worldModel.Parent = viewportFrame

				task.delay(0.1, function()
					local emoteAnim = Instance.new("Animation")
					emoteAnim.AnimationId = emoteId
					emoteAnim.Parent = worldModel

					local humanoid = emoteRig:FindFirstChild("Humanoid")
					if humanoid then
						local animator = humanoid:FindFirstChild("Animator")
						if not animator then
							animator = Instance.new("Animator")
							animator.Parent = humanoid
						end

						local animTrack = animator:LoadAnimation(emoteAnim)
						animTrack.Looped = true
						animTrack:Play()

						task.delay(0.2, function()
							local playerCharacter = Players.LocalPlayer.Character
							if playerCharacter then
								local playerHumanoid = playerCharacter:FindFirstChild("Humanoid")
								if playerHumanoid then
									local humanoidDescription = playerHumanoid:FindFirstChildWhichIsA("HumanoidDescription")
									if humanoidDescription then
										local success = pcall(function()
											humanoid:ApplyDescription(humanoidDescription)
										end)
										if not success then
											warn("Failed to apply humanoid description")
										end
									end
								end
							end
						end)
					end
				end)

				return worldModel
			end

			local viewportCam = Instance.new("Camera")
			viewportCam.Parent = viewportFrame
			viewportFrame.CurrentCamera = viewportCam

			local viewportWorldModel = CreateCharacter(emoteData.id, viewportFrame)
			if viewportWorldModel then
				local viewportCharacterRoot = viewportWorldModel.Rig:FindFirstChild("HumanoidRootPart")

				if viewportCharacterRoot then
					viewportCam.CFrame = CFrame.lookAt(
						viewportCharacterRoot.Position + Vector3.new(0, 1, -5),
						viewportCharacterRoot.Position
					)
					local mouseEnterConnection
					local mouseLeaveConnection
					local updateConnection

					mouseEnterConnection = emoteButton.MouseEnter:Connect(function()
						if imageLabel and viewportFrame then
							imageLabel.Visible = false
							viewportFrame.Visible = true

							local rot = 0
							updateConnection = game:GetService("RunService").Heartbeat:Connect(function(dt)
								rot = (rot + dt * 0.5) % 360
								local cFrame = viewportCharacterRoot.CFrame
								local angle = CFrame.Angles(0, math.rad(rot), 0)
								viewportCam.CFrame = CFrame.lookAt(
									(cFrame * angle):ToWorldSpace(CFrame.new(0, 1, -5)).Position,
									viewportCharacterRoot.CFrame.Position
								)
							end)
						end
					end)

					mouseLeaveConnection = emoteButton.MouseLeave:Connect(function()
						if imageLabel and viewportFrame then
							viewportFrame.Visible = true
							imageLabel.Visible = false

							if updateConnection then
								updateConnection:Disconnect()
								updateConnection = nil
							end
						end
					end)

					emoteButton.AncestryChanged:Connect(function()
						if not emoteButton.Parent then
							if mouseEnterConnection then
								mouseEnterConnection:Disconnect()
							end
							if mouseLeaveConnection then
								mouseLeaveConnection:Disconnect()
							end
							if updateConnection then
								updateConnection:Disconnect()
							end
							if viewportWorldModel then
								viewportWorldModel:Destroy()
							end
						end
					end)

					State.phone.emote_viewport_cache[emoteData.id] = {
						worldModel = viewportWorldModel,
						viewportCam = viewportCam,
						mouseEnterConnection = mouseEnterConnection,
						mouseLeaveConnection = mouseLeaveConnection
					}
				end
			end
		end
	end

	emoteButton.MouseButton1Click:Connect(function()
		Utility.Sound.Play("UI.MOUSE_CLICK")

		if State.phone.emotes_loaded_avatar then
			local assetId = emoteData.id:match("rbxassetid://(%d+)")
			if assetId then
				Controllers.Event:FireServer("Market.Purchase", {
					purchaseType = "catalog",
					purchaseId = assetId
				})
			end
		else
			self:PlayEmote(emoteKey, emoteData)
		end
	end)

	return emoteButton
end

function PhoneController:RenderAvatarEmotes(mainFrame)
	if not mainFrame then return end

	local emoteTemplate = mainFrame:FindFirstChild("emoteButton")
	if not emoteTemplate then return end

	emoteTemplate.Visible = false

	if not State.phone.emotes_loaded_avatar then
		for _, child in pairs(mainFrame:GetChildren()) do
			if child:IsA("ImageButton") and child.Name:match("^emoteButton") and child ~= emoteTemplate then
				child.Visible = false
			end
		end

		local customEmotes = Modules.Animation.Assets.Animations.EMOTES
		local emoteCount = 0

		for emoteKey, emoteData in pairs(customEmotes) do
			local emoteButton = self:CreateEmote(emoteTemplate, emoteKey, emoteData, emoteCount)

			State.phone.emotes_data[emoteKey] = {
				button = emoteButton,
				data = emoteData,
				category = emoteData.category or "EMOTES"
			}

			emoteButton.Visible = true
			emoteCount = emoteCount + 1
		end
		State.phone.emotes_loaded_avatar = true
	else
		for emoteKey, emoteInfo in pairs(State.phone.emotes_data) do
			if emoteInfo.button then
				emoteInfo.button.Visible = true
			end
		end
	end

	if State.avatar.currentSearch and State.avatar.currentSearch ~= "" and State.avatar.currentSearch ~= "Search" then
		self:FilterEmotes(nil, State.avatar.currentSearch)
	end

	mainFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y

	if State.avatar.currentPage == 1 then
		mainFrame.CanvasPosition = Vector2.new(0, 0)
	end

	self:SetupInfiniteScroll(mainFrame)
end

function PhoneController:LoadEmotes(scrollingFrame)
	local emoteTemplate = scrollingFrame:FindFirstChild("emoteButton")
	if not emoteTemplate then return end

	emoteTemplate.Visible = false

	local customEmotes = Modules.Animation.Assets.Animations.EMOTES
	local emoteCount = 0

	for emoteKey, emoteData in pairs(customEmotes) do
		local emoteButton = self:CreateEmote(emoteTemplate, emoteKey, emoteData, emoteCount)

		State.phone.emotes_data[emoteKey] = {
			button = emoteButton,
			data = emoteData,
			category = emoteData.category or "EMOTES"
		}

		emoteCount = emoteCount + 1
	end
end

function PhoneController:FilterEmotes(category, searchTerm)
	local customEmotes = Modules.Animation.Assets.Animations.EMOTES

	for emoteKey, emoteInfo in pairs(State.phone.emotes_data) do
		local shouldShow = true

		if category and category ~= "All" then
			local emoteCategory = emoteInfo.category
			local categoryMap = {
				["Dances"] = "DANCE",
				["Cheer"] = "CHEER",
				["Emotes"] = "EMOTES"
			}
			local mappedCategory = categoryMap[category] or category
			shouldShow = emoteCategory == mappedCategory
		end

		if shouldShow and searchTerm and searchTerm ~= "" and searchTerm ~= "Search" then
			local searchLower = string.lower(searchTerm)
			local emoteNameLower = string.lower(emoteKey)
			shouldShow = string.find(emoteNameLower, searchLower, 1, true) ~= nil
		end

		if emoteInfo.button then
			emoteInfo.button.Visible = shouldShow
		end
	end
end

--[[ Shop Functions ]]
function PhoneController:PopulateShop(container)
	if not container then return end

	if State.shop.populated then return end
	State.shop.populated = true

	local sideBarContainer = container:FindFirstChild("sideBarContainer")
	if sideBarContainer then
		self:SetupShopSidebar(sideBarContainer)
	end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if scrollingFrame then
		self:SetupShopScrolling(scrollingFrame)
	end

	self:SetupShopPurchaseButtons(container)

	local closeButton = container:FindFirstChild("closeButton")
	if closeButton then
		local originalSize = closeButton.Size
		local originalColor = closeButton.BackgroundColor3
		local originalTextColor = closeButton.TextColor3
		local isHovering = false
		local isPressed = false

		local function animateHover()
			if not isPressed then
				Utility.Controller.To(closeButton, {
					Size = UDim2.new(
						originalSize.X.Scale * 1.1,
						originalSize.X.Offset * 1.1,
						originalSize.Y.Scale * 1.1,
						originalSize.Y.Offset * 1.1
					),
					BackgroundColor3 = Color3.fromRGB(255, 100, 100),
					TextColor3 = Color3.fromRGB(255, 255, 255)
				}, {
					duration = 0.2,
					easingStyle = Enum.EasingStyle.Back,
					easingDirection = Enum.EasingDirection.Out
				})
			end
		end

		local function animateLeave()
			if not isPressed then
				Utility.Controller.To(closeButton, {
					Size = originalSize,
					BackgroundColor3 = originalColor,
					TextColor3 = originalTextColor
				}, {
					duration = 0.15,
					easingStyle = Enum.EasingStyle.Quad,
					easingDirection = Enum.EasingDirection.Out
				})
			end
		end

		local function animatePress()
			Utility.Controller.To(closeButton, {
				Size = UDim2.new(
					originalSize.X.Scale * 0.9,
					originalSize.X.Offset * 0.9,
					originalSize.Y.Scale * 0.9,
					originalSize.Y.Offset * 0.9
				),
				BackgroundColor3 = Color3.fromRGB(200, 80, 80),
				TextColor3 = Color3.fromRGB(255, 255, 255)
			}, {
				duration = 0.1,
				easingStyle = Enum.EasingStyle.Quad,
				easingDirection = Enum.EasingDirection.Out
			})
		end

		local function animateRelease()
			if isHovering then
				Utility.Controller.To(closeButton, {
					Size = UDim2.new(
						originalSize.X.Scale * 1.1,
						originalSize.X.Offset * 1.1,
						originalSize.Y.Scale * 1.1,
						originalSize.Y.Offset * 1.1
					),
					BackgroundColor3 = Color3.fromRGB(255, 100, 100),
					TextColor3 = Color3.fromRGB(255, 255, 255)
				}, {
					duration = 0.15,
					easingStyle = Enum.EasingStyle.Back,
					easingDirection = Enum.EasingDirection.Out
				})
			else
				Utility.Controller.To(closeButton, {
					Size = originalSize,
					BackgroundColor3 = originalColor,
					TextColor3 = originalTextColor
				}, {
					duration = 0.15,
					easingStyle = Enum.EasingStyle.Quad,
					easingDirection = Enum.EasingDirection.Out
				})
			end
		end

		closeButton.MouseEnter:Connect(function()
			isHovering = true
			animateHover()
		end)

		closeButton.MouseLeave:Connect(function()
			isHovering = false
			animateLeave()
		end)

		closeButton.MouseButton1Down:Connect(function()
			isPressed = true
			animatePress()
		end)

		closeButton.MouseButton1Up:Connect(function()
			isPressed = false
			animateRelease()
		end)

		closeButton.MouseButton1Click:Connect(function()
			Utility.Sound.Play("UI.MOUSE_CLICK")

			Utility.Controller.To(closeButton, {
				BackgroundColor3 = Color3.fromRGB(180, 60, 60),
				TextColor3 = Color3.fromRGB(255, 255, 255)
			}, {
				duration = 0.05,
				easingStyle = Enum.EasingStyle.Linear
			})

			task.wait(0.05)

			if isHovering then
				Utility.Controller.To(closeButton, {
					BackgroundColor3 = Color3.fromRGB(255, 100, 100),
					TextColor3 = Color3.fromRGB(255, 255, 255)
				}, {
					duration = 0.1,
					easingStyle = Enum.EasingStyle.Quad
				})
			else
				Utility.Controller.To(closeButton, {
					BackgroundColor3 = originalColor,
					TextColor3 = originalTextColor
				}, {
					duration = 0.1,
					easingStyle = Enum.EasingStyle.Quad
				})
			end

			if not State.shop.animating then
				local shopContainer = State.ui.containers.shop
				if shopContainer then
					shopContainer.Visible = false
				end
				self:AnimateShop(false)
			end
		end)
	end
end

function PhoneController:AnimateShop(isOpening)
	local homeContainer = State.ui.containers.home
	if not homeContainer then return end

	State.shop.animating = true
	self:ShopButton(false)

	if isOpening then
		local targetPosition = UDim2.new(0.5, 0, 0.5, 0)
		local targetSize = UDim2.new(1.4, 0, 0.8, 0)
		local targetRotation = 90

		homeContainer.Position = homeContainer.Position
		homeContainer.Size = homeContainer.Size
		homeContainer.Rotation = homeContainer.Rotation

		Utility.Controller.To(homeContainer, {
			Position = targetPosition,
			Size = targetSize,
			Rotation = targetRotation
		}, {
			duration = 0.6,
			easingStyle = Utility.Controller.Easing.Back,
			easingDirection = Utility.Controller.Easing.Out,
			onComplete = function()
				State.shop.animating = false
				self:ShopButton(true)
			end
		})
	else
		local originalPosition = State.ui.original_positions["homeContainer"]
		local originalSize = State.ui.original_sizes and State.ui.original_sizes["homeContainer"]
		local originalRotation = State.ui.original_rotations and State.ui.original_rotations["homeContainer"]

		if originalPosition and originalSize and originalRotation then
			Utility.Controller.To(homeContainer, {
				Position = originalPosition,
				Size = originalSize,
				Rotation = originalRotation
			}, {
				duration = 0.6,
				easingStyle = Utility.Controller.Easing.Back,
				easingDirection = Utility.Controller.Easing.Out,
				onComplete = function()
					homeContainer.Position = originalPosition
					homeContainer.Size = originalSize
					homeContainer.Rotation = originalRotation
					State.shop.animating = false
					self:ShopButton(true)
					State.phone.open_apps["shop"] = nil
					if State.phone.current_app == "shop" then
						State.phone.current_app = "home"
					end
				end
			})
		end
	end
end

function PhoneController:ShopButton(enabled)
	if State.shop.button then
		State.shop.button.Active = enabled
	end
end

function PhoneController:SetupShopSidebar(sideBarContainer)
	if not sideBarContainer then return end

	local container = sideBarContainer:FindFirstChild("container")
	if not container then return end

	local sections = {
		{ icon = "bundlesIcon", text = "bundlesText", section = "bundles" },
		{ icon = "vehiclesIcon", text = "vehiclesText", section = "vehicles" },
		{ icon = "passesIcon", text = "passesText", section = "passes" },
		{ icon = "cashIcon", text = "cashText", section = "cash" },
		{ icon = "extrasIcon", text = "extrasText", section = "extras" }
	}

	for _, sectionData in pairs(sections) do
		local icon = container:FindFirstChild(sectionData.icon)
		local text = container:FindFirstChild(sectionData.text)

		if icon and text then
			local originalIconColor = icon.ImageColor3
			local originalTextColor = text.TextColor3
			local originalIconSize = icon.Size
			local originalTextSize = text.Size
			local isHovering = false
			local isPressed = false

			local function animateHover()
				if not isPressed then
					Utility.Controller.To(icon, {
						Size = UDim2.new(
							originalIconSize.X.Scale * 1.1,
							originalIconSize.X.Offset * 1.1,
							originalIconSize.Y.Scale * 1.1,
							originalIconSize.Y.Offset * 1.1
						)
					}, {
						duration = 0.2,
						easingStyle = Enum.EasingStyle.Back,
						easingDirection = Enum.EasingDirection.Out
					})

					Utility.Controller.To(text, {
						Size = UDim2.new(
							originalTextSize.X.Scale * 1.05,
							originalTextSize.X.Offset * 1.05,
							originalTextSize.Y.Scale * 1.05,
							originalTextSize.Y.Offset * 1.05
						)
					}, {
						duration = 0.2,
						easingStyle = Enum.EasingStyle.Back,
						easingDirection = Enum.EasingDirection.Out
					})
				end
			end

			local function animateLeave()
				if not isPressed then
					Utility.Controller.To(icon, {
						Size = originalIconSize
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.Out
					})

					Utility.Controller.To(text, {
						Size = originalTextSize
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.Out
					})
				end
			end

			local function animatePress()
				Utility.Controller.To(icon, {
					Size = UDim2.new(
						originalIconSize.X.Scale * 0.95,
						originalIconSize.X.Offset * 0.95,
						originalIconSize.Y.Scale * 0.95,
						originalIconSize.Y.Offset * 0.95
					)
				}, {
					duration = 0.1,
					easingStyle = Enum.EasingStyle.Quad,
					easingDirection = Enum.EasingDirection.Out
				})

				Utility.Controller.To(text, {
					Size = UDim2.new(
						originalTextSize.X.Scale * 0.98,
						originalTextSize.X.Offset * 0.98,
						originalTextSize.Y.Scale * 0.98,
						originalTextSize.Y.Offset * 0.98
					)
				}, {
					duration = 0.1,
					easingStyle = Enum.EasingStyle.Quad,
					easingDirection = Enum.EasingDirection.Out
				})
			end

			local function animateRelease()
				if isHovering then
					Utility.Controller.To(icon, {
						Size = UDim2.new(
							originalIconSize.X.Scale * 1.1,
							originalIconSize.X.Offset * 1.1,
							originalIconSize.Y.Scale * 1.1,
							originalIconSize.Y.Offset * 1.1
						)
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Back,
						easingDirection = Enum.EasingDirection.Out
					})

					Utility.Controller.To(text, {
						Size = UDim2.new(
							originalTextSize.X.Scale * 1.05,
							originalTextSize.X.Offset * 1.05,
							originalTextSize.Y.Scale * 1.05,
							originalTextSize.Y.Offset * 1.05
						)
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Back,
						easingDirection = Enum.EasingDirection.Out
					})
				else
					Utility.Controller.To(icon, {
						Size = originalIconSize
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.Out
					})

					Utility.Controller.To(text, {
						Size = originalTextSize
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.Out
					})
				end
			end

			icon.MouseEnter:Connect(function()
				isHovering = true
				animateHover()
			end)

			icon.MouseLeave:Connect(function()
				isHovering = false
				animateLeave()
			end)

			icon.MouseButton1Down:Connect(function()
				isPressed = true
				animatePress()
			end)

			icon.MouseButton1Up:Connect(function()
				isPressed = false
				animateRelease()
			end)

			icon.MouseButton1Click:Connect(function()
				Utility.Sound.Play("UI.MOUSE_CLICK")

				self:ScrollToShopSection(sectionData.section)
				self:UpdateShopSidebarActive(sectionData.section)
			end)
		end
	end

	self:UpdateShopSidebarActive("bundles")
end

function PhoneController:SetupShopScrolling(scrollingFrame)
	if not scrollingFrame then return end

	local sections = {
		"bundles",
		"vehicles",
		"passes",
		"cash",
		"extras"
	}

	local currentSection = "bundles"
	local lastUpdateTime = 0
	local updateCooldown = 0

	local function updateActiveSection()
		local currentTime = tick()
		if currentTime - lastUpdateTime < updateCooldown then
			return
		end
		lastUpdateTime = currentTime

		local scrollPosition = scrollingFrame.CanvasPosition.Y
		local viewportHeight = scrollingFrame.AbsoluteSize.Y
		local viewportCenter = scrollPosition + (viewportHeight / 2)

		local bestSection = "bundles"
		local bestScore = -1

		local currentPosition = 0
		for _, sectionName in pairs(sections) do
			local sectionBase = scrollingFrame:FindFirstChild(sectionName .. "Base")
			if sectionBase then
				local sectionHeight = sectionBase.AbsoluteSize.Y
				local sectionTop = currentPosition
				local sectionBottom = currentPosition + sectionHeight
				local sectionCenter = currentPosition + (sectionHeight / 2)

				local distanceFromCenter = math.abs(viewportCenter - sectionCenter)
				local sectionVisible = sectionTop < (scrollPosition + viewportHeight) and sectionBottom > scrollPosition

				if sectionVisible then
					local score = 1 / (1 + distanceFromCenter)
					if score > bestScore then
						bestScore = score
						bestSection = sectionName
					end
				end

				currentPosition = currentPosition + sectionHeight
			end
		end

		if bestSection ~= currentSection then
			currentSection = bestSection
			self:UpdateShopSidebarActive(bestSection)
		end
	end

	scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(updateActiveSection)
end

function PhoneController:ScrollToShopSection(sectionName)
	local container = State.ui.containers.shop
	if not container then return end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local sections = {
		"bundles",
		"vehicles",
		"passes",
		"cash",
		"extras"
	}

	local targetPosition = 0
	local foundTarget = false

	for _, section in pairs(sections) do
		if section == sectionName then
			foundTarget = true
			break
		end

		local sectionBase = scrollingFrame:FindFirstChild(section .. "Base")
		if sectionBase then
			targetPosition = targetPosition + sectionBase.AbsoluteSize.Y
		end
	end

	if foundTarget then
		Utility.Controller.To(scrollingFrame, {
			CanvasPosition = Vector2.new(0, targetPosition)
		}, {
			duration = 0.5,
			easingStyle = Utility.Controller.Easing.Quad,
			easingDirection = Utility.Controller.Easing.Out
		})
	end
end

function PhoneController:UpdateShopSidebarActive(activeSection)
	local container = State.ui.containers.shop
	if not container then return end

	local sideBarContainer = container:FindFirstChild("sideBarContainer")
	if not sideBarContainer then return end

	local container = sideBarContainer:FindFirstChild("container")
	if not container then return end

	local sections = {
		{ icon = "bundlesIcon", text = "bundlesText", section = "bundles" },
		{ icon = "vehiclesIcon", text = "vehiclesText", section = "vehicles" },
		{ icon = "passesIcon", text = "passesText", section = "passes" },
		{ icon = "cashIcon", text = "cashText", section = "cash" },
		{ icon = "extrasIcon", text = "extrasText", section = "extras" }
	}

	for _, sectionData in pairs(sections) do
		local icon = container:FindFirstChild(sectionData.icon)
		local text = container:FindFirstChild(sectionData.text)

		if icon and text then
			if sectionData.section == activeSection then
				if icon:IsA("ImageButton") or icon:IsA("ImageLabel") then
					local existingGradient = icon:FindFirstChild("UIGradient")
					if existingGradient then
						existingGradient:Destroy()
					end

					local gradient = Instance.new("UIGradient")
					gradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 150, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
					})
					gradient.Parent = icon
				end
				text.TextColor3 = Color3.fromRGB(0, 150, 255)
			else
				if icon:IsA("ImageButton") or icon:IsA("ImageLabel") then
					local existingGradient = icon:FindFirstChild("UIGradient")
					if existingGradient then
						existingGradient:Destroy()
					end
				end
				icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
				text.TextColor3 = Color3.fromRGB(255, 255, 255)
			end
		end
	end
end

function PhoneController:SetupShopPurchaseButtons(container)
	if not container then return end

	local function SetupPurchaseButton(button, purchaseType, purchaseId, bundleFrame)
		if not button then return end

		if button:IsA("TextButton") or button:IsA("ImageButton") then
			button.BackgroundColor3 = PURCHASE_COLORS.PURCHASE

			local originalButtonSize = button.Size
			local originalButtonColor = button.BackgroundColor3
			local originalBundleSize = bundleFrame and bundleFrame.Size or UDim2.new(1, 0, 1, 0)
			local isHovering = false
			local isPressed = false

			local function animateHover()
				if not isPressed then
					if bundleFrame then
						local frameName = bundleFrame.Name
						local hoverScale = 1.02

						if frameName:find("Bundle") or frameName:find("Gamepass") or frameName:find("purchaseCashSlot") then
							hoverScale = 1.08
						end

						Utility.Controller.To(bundleFrame, {
							Size = UDim2.new(
								originalBundleSize.X.Scale * hoverScale,
								originalBundleSize.X.Offset * hoverScale,
								originalBundleSize.Y.Scale * hoverScale,
								originalBundleSize.Y.Offset * hoverScale
							)
						}, {
							duration = 0.2,
							easingStyle = Enum.EasingStyle.Back,
							easingDirection = Enum.EasingDirection.Out
						})
					end

					Utility.Controller.To(button, {
						BackgroundColor3 = Color3.fromRGB(45, 125, 45)
					}, {
						duration = 0.2,
						easingStyle = Enum.EasingStyle.Back,
						easingDirection = Enum.EasingDirection.Out
					})
				end
			end

			local function animateLeave()
				if not isPressed then
					if bundleFrame then
						Utility.Controller.To(bundleFrame, {
							Size = originalBundleSize
						}, {
							duration = 0.15,
							easingStyle = Enum.EasingStyle.Quad,
							easingDirection = Enum.EasingDirection.Out
						})
					end

					Utility.Controller.To(button, {
						BackgroundColor3 = originalButtonColor
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.Out
					})
				end
			end

			local function animatePress()
				if bundleFrame then
					local frameName = bundleFrame.Name
					local pressScale = 0.98

					if frameName:find("Bundle") or frameName:find("Gamepass") or frameName:find("purchaseCashSlot") then
						pressScale = 0.92
					end

					Utility.Controller.To(bundleFrame, {
						Size = UDim2.new(
							originalBundleSize.X.Scale * pressScale,
							originalBundleSize.X.Offset * pressScale,
							originalBundleSize.Y.Scale * pressScale,
							originalBundleSize.Y.Offset * pressScale
						)
					}, {
						duration = 0.1,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.Out
					})
				end

				Utility.Controller.To(button, {
					BackgroundColor3 = Color3.fromRGB(35, 95, 35)
				}, {
					duration = 0.1,
					easingStyle = Enum.EasingStyle.Quad,
					easingDirection = Enum.EasingDirection.Out
				})
			end

			local function animateRelease()
				if bundleFrame then
					local frameName = bundleFrame.Name
					local hoverScale = 1.02

					if frameName:find("Bundle") or frameName:find("Gamepass") or frameName:find("purchaseCashSlot") then
						hoverScale = 1.08
					end

					if isHovering then
						Utility.Controller.To(bundleFrame, {
							Size = UDim2.new(
								originalBundleSize.X.Scale * hoverScale,
								originalBundleSize.X.Offset * hoverScale,
								originalBundleSize.Y.Scale * hoverScale,
								originalBundleSize.Y.Offset * hoverScale
							)
						}, {
							duration = 0.15,
							easingStyle = Enum.EasingStyle.Back,
							easingDirection = Enum.EasingDirection.Out
						})
					else
						Utility.Controller.To(bundleFrame, {
							Size = originalBundleSize
						}, {
							duration = 0.15,
							easingStyle = Enum.EasingStyle.Quad,
							easingDirection = Enum.EasingDirection.Out
						})
					end
				end

				if isHovering then
					Utility.Controller.To(button, {
						BackgroundColor3 = Color3.fromRGB(45, 125, 45)
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Back,
						easingDirection = Enum.EasingDirection.Out
					})
				else
					Utility.Controller.To(button, {
						BackgroundColor3 = originalButtonColor
					}, {
						duration = 0.15,
						easingStyle = Enum.EasingStyle.Quad,
						easingDirection = Enum.EasingDirection.Out
					})
				end
			end

			button.MouseEnter:Connect(function()
				isHovering = true
				animateHover()
			end)

			button.MouseLeave:Connect(function()
				isHovering = false
				animateLeave()
			end)

			button.MouseButton1Down:Connect(function()
				isPressed = true
				animatePress()
			end)

			button.MouseButton1Up:Connect(function()
				isPressed = false
				animateRelease()
			end)

			button.MouseButton1Click:Connect(function()
				Utility.Sound.Play("UI.MOUSE_CLICK")

				if bundleFrame then
					local frameName = bundleFrame.Name
					local clickScale = 0.95

					if frameName:find("Bundle") or frameName:find("Gamepass") or frameName:find("purchaseCashSlot") then
						clickScale = 0.88
					end

					Utility.Controller.To(bundleFrame, {
						Size = UDim2.new(
							originalBundleSize.X.Scale * clickScale,
							originalBundleSize.X.Offset * clickScale,
							originalBundleSize.Y.Scale * clickScale,
							originalBundleSize.Y.Offset * clickScale
						)
					}, {
						duration = 0.05,
						easingStyle = Enum.EasingStyle.Linear
					})
				end

				Utility.Controller.To(button, {
					BackgroundColor3 = Color3.fromRGB(25, 75, 25)
				}, {
					duration = 0.05,
					easingStyle = Enum.EasingStyle.Linear
				})

				task.wait(0.05)

				if bundleFrame then
					local frameName = bundleFrame.Name
					local hoverScale = 1.02

					if frameName:find("Bundle") or frameName:find("Gamepass") or frameName:find("purchaseCashSlot") then
						hoverScale = 1.08
					end

					if isHovering then
						Utility.Controller.To(bundleFrame, {
							Size = UDim2.new(
								originalBundleSize.X.Scale * hoverScale,
								originalBundleSize.X.Offset * hoverScale,
								originalBundleSize.Y.Scale * hoverScale,
								originalBundleSize.Y.Offset * hoverScale
							)
						}, {
							duration = 0.1,
							easingStyle = Enum.EasingStyle.Quad
						})
					else
						Utility.Controller.To(bundleFrame, {
							Size = originalBundleSize
						}, {
							duration = 0.1,
							easingStyle = Enum.EasingStyle.Quad
						})
					end
				end

				if isHovering then
					Utility.Controller.To(button, {
						BackgroundColor3 = Color3.fromRGB(45, 125, 45)
					}, {
						duration = 0.1,
						easingStyle = Enum.EasingStyle.Quad
					})
				else
					Utility.Controller.To(button, {
						BackgroundColor3 = originalButtonColor
					}, {
						duration = 0.1,
						easingStyle = Enum.EasingStyle.Quad
					})
				end

				Controllers.Event:FireServer("Market.Purchase", {
					purchaseType = purchaseType,
					purchaseId = purchaseId
				})
			end)
		end
	end

	local scrollingFrame = container:FindFirstChild("ScrollingFrame")
	if not scrollingFrame then return end

	local bundlesBase = scrollingFrame:FindFirstChild("bundlesBase")
	if bundlesBase then
		local vehiclesBundle = bundlesBase:FindFirstChild("vehiclesBundle")
		if vehiclesBundle then
			local robuxPurchaseButton = vehiclesBundle:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "bundle", 123456789, vehiclesBundle)
		end

		local paparazziBundle = bundlesBase:FindFirstChild("paparazziBundle")
		if paparazziBundle then
			local robuxPurchaseButton = paparazziBundle:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "gamePass", 1179850286, paparazziBundle)
		end

		local premiumHousesBundle = bundlesBase:FindFirstChild("premiumHousesBundle")
		if premiumHousesBundle then
			local robuxPurchaseButton = premiumHousesBundle:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "bundle", 345678901, premiumHousesBundle)
		end
	end

	local vehiclesBase = scrollingFrame:FindFirstChild("vehiclesBase")
	if vehiclesBase then
		local premiumVehicle01 = vehiclesBase:FindFirstChild("premiumVehicle01")
		if premiumVehicle01 then
			local robuxPurchaseButton = premiumVehicle01:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "product", 1001, premiumVehicle01)
		end

		local premiumVehicle02 = vehiclesBase:FindFirstChild("premiumVehicle02")
		if premiumVehicle02 then
			local robuxPurchaseButton = premiumVehicle02:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "product", 1002, premiumVehicle02)
		end
	end

	local passesBase = scrollingFrame:FindFirstChild("passesBase")
	if passesBase then
		local principalGamepass = passesBase:FindFirstChild("principalGamepass")
		if principalGamepass then
			local robuxPurchaseButton = principalGamepass:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "gamepass", 1179970296, principalGamepass)
		end

		local securityGamepass = passesBase:FindFirstChild("securityGamepass")
		if securityGamepass then
			local robuxPurchaseButton = securityGamepass:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "gamepass", 1177692576, securityGamepass)
		end

		local nurseGamepaass = passesBase:FindFirstChild("nurseGamepaass")
		if nurseGamepaass then
			local robuxPurchaseButton = nurseGamepaass:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "gamepass", 1175559958, nurseGamepaass)
		end

		local penthouseGamepass = passesBase:FindFirstChild("penthouseGamepass")
		if penthouseGamepass then
			local robuxPurchaseButton = penthouseGamepass:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "gamepass", 1512362487, penthouseGamepass)
		end
	end

	local cashBase = scrollingFrame:FindFirstChild("cashBase")
	if cashBase then
		local houseBase = cashBase:FindFirstChild("houseBase")
		if houseBase then
			local main = houseBase:FindFirstChild("main")
			if main then
				local purchaseSlot01 = main:FindFirstChild("purchaseCashSlot01")
				if purchaseSlot01 then
					SetupPurchaseButton(purchaseSlot01, "product", 3001, purchaseSlot01)
				end

				local purchaseSlot02 = main:FindFirstChild("purchaseCashSlot02")
				if purchaseSlot02 then
					SetupPurchaseButton(purchaseSlot02, "product", 3002, purchaseSlot02)
				end

				local purchaseSlot03 = main:FindFirstChild("purchaseCashSlot03")
				if purchaseSlot03 then
					SetupPurchaseButton(purchaseSlot03, "product", 3003, purchaseSlot03)
				end

				local purchaseSlot04 = main:FindFirstChild("purchaseCashSlot04")
				if purchaseSlot04 then
					SetupPurchaseButton(purchaseSlot04, "product", 3004, purchaseSlot04)
				end

				local purchaseSlot05 = main:FindFirstChild("purchaseCashSlot05")
				if purchaseSlot05 then
					SetupPurchaseButton(purchaseSlot05, "product", 3005, purchaseSlot05)
				end

				local purchaseSlot06 = main:FindFirstChild("purchaseCashSlot06")
				if purchaseSlot06 then
					SetupPurchaseButton(purchaseSlot06, "product", 3006, purchaseSlot06)
				end
			end
		end
	end

	local extrasBase = scrollingFrame:FindFirstChild("extrasBase")
	if extrasBase then
		local extraSpeedBase = extrasBase:FindFirstChild("extraSpeedBase")
		if extraSpeedBase then
			local robuxPurchaseButton = extraSpeedBase:FindFirstChild("robuxPurchaseButton")
			SetupPurchaseButton(robuxPurchaseButton, "gamepass", 567890123, extraSpeedBase)
		end

		local container = extrasBase:FindFirstChild("container")
		if container then
			local purpleWallpaperBase = container:FindFirstChild("purpleWallpaperBase")
			if purpleWallpaperBase then
				local robuxPurchaseButton = purpleWallpaperBase:FindFirstChild("robuxPurchaseButton")
				SetupPurchaseButton(robuxPurchaseButton, "product", 3447837020, purpleWallpaperBase)
			end

			local greenWallpaperBase = container:FindFirstChild("greenWallpaperBase")
			if greenWallpaperBase then
				local robuxPurchaseButton = greenWallpaperBase:FindFirstChild("robuxPurchaseButton")
				SetupPurchaseButton(robuxPurchaseButton, "product", 3447837655, greenWallpaperBase)
			end

			local yellowWallpaperBase = container:FindFirstChild("yellowWallpaperBase")
			if yellowWallpaperBase then
				local robuxPurchaseButton = yellowWallpaperBase:FindFirstChild("robuxPurchaseButton")
				SetupPurchaseButton(robuxPurchaseButton, "product", 3447837842, yellowWallpaperBase)
			end
		end
	end
end

--[[ Camera Functions ]]
function PhoneController:SetAvatarEditorCamera()
	local character = LocalPlayer.Character
	if not character then return end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	local head = character:FindFirstChild("Head")
	local targetPosition = head and head.Position or humanoidRootPart.Position

	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CameraSubject = nil

		local characterPosition = humanoidRootPart.Position
		local distance = State.avatar.cameraDistance
		local cameraOffset = Vector3.new(-distance * 0.3, 2, -distance)
		local targetCameraPosition = characterPosition + cameraOffset
		local targetCameraCFrame = CFrame.new(targetCameraPosition) * CFrame.Angles(0, math.rad(180), 0)

		camera.CFrame = targetCameraCFrame

		local lookDirection = (targetCameraPosition - characterPosition).Unit
		local targetCFrame = CFrame.new(characterPosition, characterPosition + lookDirection)
		humanoidRootPart.CFrame = targetCFrame

		local initialRotation = math.atan2(lookDirection.X, lookDirection.Z)
		State.avatar.characterRotation = math.deg(initialRotation)
	end
end

function PhoneController:RotateCharacter()
	local character = LocalPlayer.Character
	if not character then return end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	local camera = workspace.CurrentCamera
	if not camera then return end

	local characterPosition = humanoidRootPart.Position
	local rotation = State.avatar.characterRotation
	local angle = math.rad(rotation)

	local lookDirection = Vector3.new(math.sin(angle), 0, math.cos(angle))
	local targetCFrame = CFrame.new(characterPosition, characterPosition + lookDirection)
	humanoidRootPart.CFrame = targetCFrame
end

function PhoneController:UpdateAvatarCamera()
	local character = LocalPlayer.Character
	if not character then return end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	local camera = workspace.CurrentCamera
	if not camera then return end

	local characterPosition = humanoidRootPart.Position
	local distance = State.avatar.cameraDistance

	local cameraOffset = Vector3.new(-distance * 0.3, 2, -distance)
	local targetCameraPosition = characterPosition + cameraOffset
	local targetCameraCFrame = CFrame.new(targetCameraPosition) * CFrame.Angles(0, math.rad(180), 0)

	camera.CFrame = targetCameraCFrame

	self:RotateCharacter()
end

function PhoneController:SetupAvatarCharacterControls()
	self:CleanupAvatarCharacterControls()

	local UserInputService = game:GetService("UserInputService")

	State.avatar.cameraConnections.heartbeat = game:GetService("RunService").Heartbeat:Connect(function()
		local camera = workspace.CurrentCamera
		if camera and State.current_app == "avatar" then
			if camera.CameraType ~= Enum.CameraType.Scriptable then
				camera.CameraType = Enum.CameraType.Scriptable
			end
			if camera.CameraSubject ~= nil then
				camera.CameraSubject = nil
			end

			local character = LocalPlayer.Character
			if character then
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				if humanoidRootPart then
					local characterPosition = humanoidRootPart.Position
					local distance = State.avatar.cameraDistance
					local cameraOffset = Vector3.new(-distance * 0.3, 2, -distance)
					local targetCameraPosition = characterPosition + cameraOffset
					local targetCameraCFrame = CFrame.new(targetCameraPosition) * CFrame.Angles(0, math.rad(180), 0)
					camera.CFrame = targetCameraCFrame
				end
			end
		end
	end)

	State.avatar.cameraConnections.mouseWheel = UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseWheel and not gameProcessed then
			local zoomDelta = input.Position.Z * 2
			State.avatar.cameraDistance = math.clamp(State.avatar.cameraDistance - zoomDelta, 4, 20)
			self:UpdateAvatarCamera()
		end
	end)

	State.avatar.cameraConnections.mouseButton2 = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseButton2 and not gameProcessed then
			State.avatar.isDragging = true
			State.avatar.lastMousePosition = UserInputService:GetMouseLocation()
		end
	end)

	State.avatar.cameraConnections.mouseButton2End = UserInputService.InputEnded:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseButton2 and not gameProcessed then
			State.avatar.isDragging = false
		end
	end)

	State.avatar.cameraConnections.mouseMove = UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseMovement and State.avatar.isDragging and not gameProcessed then
			local currentMousePosition = UserInputService:GetMouseLocation()
			local deltaX = currentMousePosition.X - State.avatar.lastMousePosition.X

			State.avatar.characterRotation = State.avatar.characterRotation + (deltaX * 0.5)
			self:RotateCharacter()

			State.avatar.lastMousePosition = currentMousePosition
		end
	end)
end

function PhoneController:CleanupAvatarCharacterControls()
	if State.avatar.cameraConnections then
		for _, connection in pairs(State.avatar.cameraConnections) do
			if connection and typeof(connection) == "RBXScriptConnection" then
				pcall(function()
					connection:Disconnect()
				end)
			end
		end
		State.avatar.cameraConnections = {}
	end

	if State.avatar.scrollConnection then
		if typeof(State.avatar.scrollConnection) == "RBXScriptConnection" then
			pcall(function()
				State.avatar.scrollConnection:Disconnect()
			end)
		end
		State.avatar.scrollConnection = nil
	end

	State.avatar.isDragging = false
	State.avatar.lastMousePosition = nil
end

function PhoneController:CleanupColorPickerControls()
	if State.avatarColorPickerConnections then
		for _, connection in pairs(State.avatarColorPickerConnections) do
			if connection and typeof(connection) == "RBXScriptConnection" then
				pcall(function()
					connection:Disconnect()
				end)
			end
		end
		State.avatarColorPickerConnections = nil
	end
end

function PhoneController:ResetCamera()
	self:CleanupAvatarCharacterControls()
	self:CleanupColorPickerControls()

	task.wait()

	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Custom
		camera.CameraSubject = nil

		local character = LocalPlayer.Character
		if character then
			local humanoid = character:FindFirstChild("Humanoid")
			if humanoid then
				camera.CameraSubject = humanoid
			end
		end

		camera.FieldOfView = 70
	end
end

function PhoneController:ClosePlotGui()
	local plotGui = PlayerGui:FindFirstChild("PlotGui")
	if plotGui then
		plotGui.Enabled = false
	end

	local camera = workspace.CurrentCamera
	if camera then
		Utility.Camera.Unlock(camera)
	end
end

function PhoneController:ShowBundleContainer(bundleContainer, bundleInfo)
	if not bundleContainer or not bundleInfo then return end

	bundleContainer.Visible = true

	local bundleText = bundleContainer:FindFirstChild("bundleText")
	if bundleText then
		bundleText.Text = bundleInfo.Name or "Bundle"
	end

	local paperTextureBase = bundleContainer:FindFirstChild("paperTextureBase")
	if not paperTextureBase then return end

	local main = paperTextureBase:FindFirstChild("main")
	if not main then return end

	local itemTemplate = main:FindFirstChild("itemTemplate")
	if not itemTemplate then return end

	itemTemplate.Visible = false

	for _, child in pairs(main:GetChildren()) do
		if child.Name:match("^itemSlot") and child ~= itemTemplate then
			child:Destroy()
		end
	end

	if bundleInfo.Items then
		local validItemCount = 0
		for i, bundledItem in ipairs(bundleInfo.Items) do
			local assetId = bundledItem.Id or bundledItem.AssetId
			local itemType = bundledItem.Type

			if assetId and itemType == "Asset" then
				validItemCount = validItemCount + 1
				local itemSlot = itemTemplate:Clone()
				itemSlot.Name = "itemSlot" .. validItemCount
				itemSlot.Parent = main

				local imageUrl = "rbxthumb://type=Asset&id=" .. assetId .. "&w=420&h=420"
				itemSlot.Image = imageUrl
				itemSlot.BackgroundTransparency = 1
				itemSlot.ImageTransparency = 0

				local stroke = itemSlot:FindFirstChildOfClass("UIStroke")
				if stroke then
					stroke.Color = Color3.fromRGB(0, 0, 0)
				end

				Utility.Preset.SetupButton(itemSlot, {
					sound = true,
					hover = true,
					press = true,
					onClick = function()
						self:EquipBundleItem(bundledItem, bundleInfo, itemSlot)
					end
				})

				itemSlot.Visible = true
			end
		end
	end

	local equipButton = paperTextureBase:FindFirstChild("equipButton")
	if equipButton then
		Utility.Preset.SetupButton(equipButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:SelectAllBundleItems(main, bundleInfo)
			end
		})
	end

	local closeButton = bundleContainer:FindFirstChild("closeButton")
	if closeButton then
		Utility.Preset.SetupButton(closeButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:CloseBundleContainer()
			end
		})
	end
end

function PhoneController:EquipBundleItem(bundledItem, bundleInfo, itemSlot)
	local assetId = bundledItem.Id or bundledItem.AssetId
	if not assetId then return end

	local stroke = itemSlot:FindFirstChildOfClass("UIStroke")
	local wasSelected = false
	if stroke then
		wasSelected = stroke.Color == Color3.fromRGB(70, 169, 248)
		if wasSelected then
			stroke.Color = Color3.fromRGB(0, 0, 0)
		else
			stroke.Color = Color3.fromRGB(70, 169, 248)
		end
	end

	if wasSelected then
		if bundleInfo.BundleType == "AvatarAnimations" or bundleInfo.BundleType == "Animations" then
			Controllers.Event:FireServer("Catalog.Animation", {
				assetIds = {assetId},
				unequip = true
			})
			self:WaitForAvatarUpdate(assetId, "animation")
			task.wait(0.1)
			self:RefreshAvatarItemHotbar()
		elseif bundleInfo.BundleType == "BodyParts" then
			Controllers.Event:FireServer("Catalog.Unequip", {
				assetId = assetId
			})
			self:WaitForAvatarUpdate(assetId, "bodypart")
			task.wait(0.1)
			self:RefreshAvatarItemHotbar()
		end
	else
		if bundleInfo.BundleType == "AvatarAnimations" or bundleInfo.BundleType == "Animations" then
			Controllers.Event:FireServer("Catalog.Animation", {
				assetIds = {assetId}
			})
			self:WaitForAvatarUpdate(assetId, "animation")
			task.wait(0.1)
			self:RefreshAvatarItemHotbar()
		elseif bundleInfo.BundleType == "BodyParts" then
			Controllers.Event:FireServer("Catalog.Equip", {
				assetItems = {
					{
						assetId = assetId
					}
				}
			})
			self:WaitForAvatarUpdate(assetId, "bodypart")
			task.wait(0.1)
			self:RefreshAvatarItemHotbar()
		end
	end
end

function PhoneController:SelectAllBundleItems(main, bundleInfo)
	local selectedItems = {}
	local newlySelectedItems = {}

	for _, child in pairs(main:GetChildren()) do
		if child.Name:match("^itemSlot") then
			local stroke = child:FindFirstChildOfClass("UIStroke")
			local wasAlreadySelected = false

			if stroke then
				wasAlreadySelected = stroke.Color == Color3.fromRGB(70, 169, 248)
				stroke.Color = Color3.fromRGB(70, 169, 248)
			end

			local itemIndex = tonumber(child.Name:match("itemSlot(%d+)"))
			if itemIndex and bundleInfo.Items and bundleInfo.Items[itemIndex] then
				table.insert(selectedItems, bundleInfo.Items[itemIndex])

				if not wasAlreadySelected then
					table.insert(newlySelectedItems, bundleInfo.Items[itemIndex])
				end
			end
		end
	end

	if #newlySelectedItems > 0 then
		if bundleInfo.BundleType == "AvatarAnimations" or bundleInfo.BundleType == "Animations" then
			local animationIds = {}
			for _, item in ipairs(newlySelectedItems) do
				local assetId = item.Id or item.AssetId
				if assetId then
					table.insert(animationIds, assetId)
				end
			end

			if #animationIds > 0 then
				Controllers.Event:FireServer("Catalog.Animation", {
					assetIds = animationIds
				})

				for i, assetId in ipairs(animationIds) do
					self:WaitForAvatarUpdate(assetId, "animation")
				end

				task.wait(0.1)
				self:RefreshAvatarItemHotbar()
			end
		elseif bundleInfo.BundleType == "BodyParts" then
			local bodypartItems = {}
			for _, item in ipairs(newlySelectedItems) do
				local assetId = item.Id or item.AssetId
				if assetId then
					table.insert(bodypartItems, {
						assetId = assetId
					})
				end
			end

			if #bodypartItems > 0 then
				Controllers.Event:FireServer("Catalog.Equip", {
					assetItems = bodypartItems
				})

				for _, item in ipairs(bodypartItems) do
					self:WaitForAvatarUpdate(item.assetId, "bodypart")
				end

				task.wait(0.1)
				self:RefreshAvatarItemHotbar()
			end
		end
	end

	task.wait(0.1)
	self:RefreshAvatarItemHotbar()
end

function PhoneController:CloseBundleContainer()
	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then return end

	local bundleContainer = avatarGui:FindFirstChild("bundleContainer")
	if bundleContainer then
		bundleContainer.Visible = false
	end

	if State.equippingBundle then
		State.equippingBundle = false
	end

	State.currentBundleInfo = nil
	State.avatarUpdateDebounce = {}
end

function PhoneController:ToggleBundleItemSelection(itemSlot, bundledItem)
	local stroke = itemSlot:FindFirstChildOfClass("UIStroke")
	if stroke then
		if stroke.Color == Color3.fromRGB(70, 169, 248) then
			stroke.Color = Color3.fromRGB(0, 0, 0)
		else
			stroke.Color = Color3.fromRGB(70, 169, 248)
		end
	end
end

function PhoneController:EquipSelectedBundleItems(bundleInfo)
	if State.equippingBundle then
		return
	end

	State.equippingBundle = true

	local avatarGui = PlayerGui:FindFirstChild("AvatarGui")
	if not avatarGui then
		State.equippingBundle = false
		return
	end

	local bundleContainer = avatarGui:FindFirstChild("bundleContainer")
	if not bundleContainer then 
		State.equippingBundle = false
		return 
	end

	local paperTextureBase = bundleContainer:FindFirstChild("paperTextureBase")
	if not paperTextureBase then 
		State.equippingBundle = false
		return 
	end

	local main = paperTextureBase:FindFirstChild("main")
	if not main then 
		State.equippingBundle = false
		return 
	end

	local selectedItems = {}
	local validItems = {}

	for _, item in ipairs(bundleInfo.Items) do
		local assetId = item.Id or item.AssetId
		local itemType = item.Type
		if assetId and itemType == "Asset" then
			table.insert(validItems, item)
		end
	end

	for _, child in pairs(main:GetChildren()) do
		if child.Name:match("^itemSlot") then
			local stroke = child:FindFirstChildOfClass("UIStroke")
			if stroke and stroke.Color == Color3.fromRGB(70, 169, 248) then
				local itemIndex = tonumber(child.Name:match("itemSlot(%d+)"))
				if itemIndex and validItems[itemIndex] then
					table.insert(selectedItems, validItems[itemIndex])
				end
			end
		end
	end

	if bundleInfo.BundleType == "AvatarAnimations" or bundleInfo.BundleType == "Animations" then
		local animationIds = {}
		for _, item in ipairs(selectedItems) do
			local assetId = item.Id or item.AssetId
			if assetId then
				table.insert(animationIds, assetId)
			end
		end

		if #animationIds > 0 then
			Controllers.Event:FireServer("Catalog.Animation", {
				assetIds = animationIds
			})

			for _, assetId in ipairs(animationIds) do
				self:WaitForAvatarUpdate(assetId, "animation")
			end

			task.wait(0.1)
			self:RefreshAvatarItemHotbar()
		end
	elseif bundleInfo.BundleType == "BodyParts" then
		local bodypartItems = {}
		for _, item in ipairs(selectedItems) do
			local assetId = item.Id or item.AssetId
			if assetId then
				table.insert(bodypartItems, {
					assetId = assetId
				})
			end
		end

		if #bodypartItems > 0 then
			Controllers.Event:FireServer("Catalog.Equip", {
				assetItems = bodypartItems
			})

			for _, item in ipairs(bodypartItems) do
				self:WaitForAvatarUpdate(item.assetId, "bodypart")
			end

			task.wait(0.1)
			self:RefreshAvatarItemHotbar()
		end
	end

	bundleContainer.Visible = false
	task.wait(0.1)
	State.equippingBundle = false
end

function PhoneController:ShowLimitNotification(accessoryType)
	if State.limitNotificationShowing then
		return
	end

	State.limitNotificationShowing = true
	local partyGui = PlayerGui:FindFirstChild("PartyGui")
	if not partyGui then
		State.limitNotificationShowing = false
		return
	end

	local container = partyGui:FindFirstChild("container")
	if not container then return end
	container.Visible = true

	if not State.ui.original_positions.limitNotificationContainer then
		State.ui.original_positions.limitNotificationContainer = container.Position
	end

	local originalPosition = State.ui.original_positions.limitNotificationContainer

	container.Position = UDim2.new(-0.5, 0, originalPosition.Y.Scale, originalPosition.Y.Offset)

	Utility.Controller.Tween(container, {
		Position = originalPosition
	}, {
		duration = 0.3,
		easingStyle = Enum.EasingStyle.Back,
		easingDirection = Enum.EasingDirection.Out
	})

	local headerFrame = container:FindFirstChild("header")
	if headerFrame then
		local partyInviteText = headerFrame:FindFirstChild("partyInviteText")
		if partyInviteText and partyInviteText:IsA("TextLabel") then
			partyInviteText.Text = "Item Limit Reached"
		end
	end

	local mainFrame = container:FindFirstChild("main")
	if mainFrame then
		local throwPartyText = mainFrame:FindFirstChild("throwPartyText")
		if throwPartyText and throwPartyText:IsA("TextLabel") then
			throwPartyText.Text = string.format("Too many %s equipped. Please remove some items first.", accessoryType)
		end
	end

	local buttonOptions = container:FindFirstChild("buttonOptions")
	if buttonOptions then
		buttonOptions.Visible = false
	end

	partyGui.Enabled = true

	task.delay(5, function()
		if partyGui and partyGui.Enabled then
			local currentPosition = container.Position
			Utility.Controller.Tween(container, {
				Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
			}, {
				duration = 0.3,
				easingStyle = Enum.EasingStyle.Quad,
				easingDirection = Enum.EasingDirection.In
			})
			task.wait(0.3)
			partyGui.Enabled = false
			container.Position = UDim2.new(-0.5, 0, currentPosition.Y.Scale, currentPosition.Y.Offset)
			State.limitNotificationShowing = false
		end
	end)
end

function PhoneController:ShowCameras(cameras)
	local plotGui = PlayerGui:FindFirstChild("PlotGui")
	if not plotGui then return end

	State.housing.plot_cameras = cameras
	State.housing.current_plot_index = 1

	plotGui.Enabled = true
	self:ClosePhone()

	local container = plotGui:FindFirstChild("container")
	if not container then return end

	local teleportButton = container:FindFirstChild("teleportButton")
	if teleportButton then
		teleportButton.Visible = false
	end

	local camera = workspace.CurrentCamera
	if camera then
		Utility.Camera.Lock(camera)
	end

	self:UpdateDisplay(plotGui)
	self:UpdateCameraView()

	local leftButton = container:FindFirstChild("leftButton")
	if leftButton then
		Utility.Preset.SetupButton(leftButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:NavigateCamera(plotGui, -1)
			end
		})
	end

	local rightButton = container:FindFirstChild("rightButton")
	if rightButton then
		Utility.Preset.SetupButton(rightButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:NavigateCamera(plotGui, 1)
			end
		})
	end

	local selectButton = container:FindFirstChild("selectButton")
	if selectButton then
		selectButton.Text = "View Camera"
		Utility.Preset.SetupButton(selectButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				local currentCamera = State.housing.plot_cameras[State.housing.current_plot_index]
				if currentCamera then
					self:SetCamera(currentCamera.name, currentCamera.propertyId)
				end
				plotGui.Enabled = false

				local camera = workspace.CurrentCamera
				if camera then
					Utility.Camera.Unlock(camera)
				end
			end
		})
	end
end

function PhoneController:NavigateCamera(plotGui, direction)
	if not State.housing.plot_cameras or #State.housing.plot_cameras == 0 then return end

	local currentTime = tick()
	if currentTime - State.housing.camera_debounce < 0.2 then
		return
	end
	State.housing.camera_debounce = currentTime

	State.housing.current_plot_index = State.housing.current_plot_index + direction

	if State.housing.current_plot_index > #State.housing.plot_cameras then
		State.housing.current_plot_index = 1
	elseif State.housing.current_plot_index < 1 then
		State.housing.current_plot_index = #State.housing.plot_cameras
	end

	self:UpdateDisplay(plotGui)
	self:UpdateCameraView()
end

function PhoneController:UpdateCameraView()
	if not State.housing.plot_cameras or #State.housing.plot_cameras == 0 then return end

	local currentCamera = State.housing.plot_cameras[State.housing.current_plot_index]
	if not currentCamera then return end

	local objectsFolder = workspace:FindFirstChild("Instances")
	if not objectsFolder then return end

	local nodesFolder = nil
	if State.housing.property_type == "house" then
		local plotsFolder = objectsFolder:FindFirstChild("Plots")
		if plotsFolder then
			local plotId = State.housing.plot_id or State.housing.property_id or currentCamera.propertyId
			local plotModel = plotsFolder:FindFirstChild(plotId)
			if plotModel then
				local houseModel = plotModel:FindFirstChild("House")
				if houseModel then
					nodesFolder = houseModel:FindFirstChild("Nodes")
				end
			end
		end
	elseif State.housing.property_type == "apartment" then
		local apartmentsFolder = objectsFolder:FindFirstChild("Apartments")
		if apartmentsFolder then
			for _, apartmentModel in pairs(apartmentsFolder:GetChildren()) do
				if apartmentModel:IsA("Model") or apartmentModel:IsA("Folder") then
					local aptNodesFolder = apartmentModel:FindFirstChild("Nodes")
					if aptNodesFolder then
						nodesFolder = aptNodesFolder
						break
					end
				end
			end
		end
	end

	if not nodesFolder then return end

	local cameraNode = nodesFolder:FindFirstChild("Camera_" .. currentCamera.name)
	if not cameraNode then
		cameraNode = nodesFolder:FindFirstChild("Camera")
	end

	if cameraNode then
		local camera = workspace.CurrentCamera
		if camera then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = cameraNode.CFrame
		end
	end
end

function PhoneController:ShowCameraGui(cameras)
	State.housing.plot_cameras = cameras
	State.housing.current_plot_index = 1

	local cameraGui = Players.LocalPlayer.PlayerGui:FindFirstChild("CameraGui")
	if not cameraGui then
		warn("CameraGui not found in PlayerGui")
		return
	end

	cameraGui.Enabled = true

	local container = cameraGui:FindFirstChild("container")
	if not container then
		warn("Container not found in CameraGui")
		return
	end

	local buttonsBase = container:FindFirstChild("buttonsBase")
	if not buttonsBase then
		warn("buttonsBase not found in container")
		return
	end

	local leftButton = buttonsBase:FindFirstChild("leftButton")
	local rightButton = buttonsBase:FindFirstChild("rightButton")
	local cameraLocationText = buttonsBase:FindFirstChild("cameraLocationText")

	if not leftButton or not rightButton or not cameraLocationText then
		warn("Required buttons not found in buttonsBase")
		return
	end

	local recordBase = container:FindFirstChild("recordBase")
	if not recordBase then
		warn("recordBase not found in container")
		return
	end

	local exitButton = container:FindFirstChild("exitButton")
	if not exitButton then
		warn("exitButton not found in container")
		return
	end

	Utility.Preset.SetupButton(leftButton, {
		sound = true,
		hover = true,
		press = true,
		onClick = function()
			self:NavigateCameraGui(-1)
		end
	})

	Utility.Preset.SetupButton(rightButton, {
		sound = true,
		hover = true,
		press = true,
		onClick = function()
			self:NavigateCameraGui(1)
		end
	})

	Utility.Preset.SetupButton(exitButton, {
		sound = true,
		hover = true,
		press = true,
		onClick = function()
			self:CloseCameraGui()
		end
	})

	self:ApplyCameraColorCorrection(true)

	local recordButton = recordBase:FindFirstChild("recordButton")
	if recordButton then
		self:StartRecordAnimation(recordButton)
	end

	self:UpdateCameraGuiView()
end

function PhoneController:NavigateCameraGui(direction)
	if not State.housing.plot_cameras or #State.housing.plot_cameras == 0 then return end

	local currentTime = tick()
	if currentTime - State.housing.camera_debounce < 0.2 then
		return
	end
	State.housing.camera_debounce = currentTime

	State.housing.current_plot_index = State.housing.current_plot_index + direction

	if State.housing.current_plot_index > #State.housing.plot_cameras then
		State.housing.current_plot_index = 1
	elseif State.housing.current_plot_index < 1 then
		State.housing.current_plot_index = #State.housing.plot_cameras
	end

	self:UpdateCameraGuiView()
end

function PhoneController:UpdateCameraGuiView()
	if not State.housing.plot_cameras or #State.housing.plot_cameras == 0 then return end

	local currentCamera = State.housing.plot_cameras[State.housing.current_plot_index]
	if not currentCamera then return end

	local cameraGui = Players.LocalPlayer.PlayerGui:FindFirstChild("CameraGui")
	if not cameraGui then return end

	local container = cameraGui:FindFirstChild("container")
	if not container then return end

	local buttonsBase = container:FindFirstChild("buttonsBase")
	if buttonsBase then
		local cameraLocationText = buttonsBase:FindFirstChild("cameraLocationText")
		if cameraLocationText then
			local displayName = self:FormatCameraName(currentCamera.name)
			cameraLocationText.Text = displayName or ("Camera " .. State.housing.current_plot_index)
		end
	end

	local objectsFolder = workspace:FindFirstChild("Instances")
	if not objectsFolder then return end

	local nodesFolder = nil
	if State.housing.property_type == "house" then
		local plotsFolder = objectsFolder:FindFirstChild("Plots")
		if plotsFolder then
			local plotId = State.housing.plot_id or State.housing.property_id or currentCamera.propertyId
			local plotModel = plotsFolder:FindFirstChild(plotId)
			if plotModel then
				local houseModel = plotModel:FindFirstChild("House")
				if houseModel then
					nodesFolder = houseModel:FindFirstChild("Nodes")
				end
			end
		end
	elseif State.housing.property_type == "apartment" then
		local apartmentsFolder = objectsFolder:FindFirstChild("Apartments")
		if apartmentsFolder then
			for _, apartmentModel in pairs(apartmentsFolder:GetChildren()) do
				if apartmentModel:IsA("Model") or apartmentModel:IsA("Folder") then
					local aptNodesFolder = apartmentModel:FindFirstChild("Nodes")
					if aptNodesFolder then
						nodesFolder = aptNodesFolder
						break
					end
				end
			end
		end
	end

	if not nodesFolder then return end

	local cameraNode = nodesFolder:FindFirstChild("Camera_" .. currentCamera.name)
	if not cameraNode then
		cameraNode = nodesFolder:FindFirstChild("Camera")
	end

	if cameraNode then
		local camera = workspace.CurrentCamera
		if camera then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = cameraNode.CFrame
		end
	end
end

function PhoneController:StartRecordAnimation(recordButton)
	if not recordButton then return end

	local tween = Utility.Controller.Tween(recordButton, {
		BackgroundTransparency = 0.8
	}, {
		duration = 1,
		easingStyle = Enum.EasingStyle.Linear,
		easingDirection = Enum.EasingDirection.InOut,
		repeatCount = -1,
		reverses = true
	})

	State.cameraGui = State.cameraGui or {}
	State.cameraGui.recordTween = tween
end

function PhoneController:ApplyCameraColorCorrection(isBlackAndWhite)
	local camera = workspace.CurrentCamera

	if not camera:FindFirstChild("ColorCorrectionEffect") then
		local colorCorrection = Instance.new("ColorCorrectionEffect")
		colorCorrection.Name = "ColorCorrectionEffect"
		colorCorrection.Parent = camera
	end

	local colorCorrection = camera:FindFirstChild("ColorCorrectionEffect")
	if colorCorrection then
		if isBlackAndWhite then
			colorCorrection.Saturation = -1
			colorCorrection.Contrast = 0.2
			colorCorrection.Brightness = 0.1
		else
			colorCorrection.Saturation = 0
			colorCorrection.Contrast = 0
			colorCorrection.Brightness = 0
		end
	end
end

function PhoneController:FormatCameraName(cameraName)
	if not cameraName then return "Unknown Camera" end

	local displayName = cameraName:gsub("^Camera_", "")

	displayName = displayName:gsub("_", " ")

	displayName = displayName:gsub("(%l)(%u)", "%1 %2")

	local words = {}
	for word in displayName:gmatch("%S+") do
		local capitalizedWord = word:gsub("(%w)", function(first)
			return first:upper()
		end, 1)
		table.insert(words, capitalizedWord)
	end

	return table.concat(words, " ")
end

function PhoneController:CloseCameraGui()
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Custom
	end

	self:ApplyCameraColorCorrection(false)

	local cameraGui = Players.LocalPlayer.PlayerGui:FindFirstChild("CameraGui")
	if cameraGui then
		cameraGui.Enabled = false
	end

	if State.cameraGui and State.cameraGui.recordTween then
		State.cameraGui.recordTween:Cancel()
		State.cameraGui.recordTween = nil
	end

	State.housing.plot_cameras = nil
	State.housing.current_plot_index = 1
end

function PhoneController:SetCamera(cameraType, plotId)
	local nodesFolder = workspace:FindFirstChild("Nodes")
	if not nodesFolder then return end

	local cameraNode = nil

	if cameraType then
		cameraNode = nodesFolder:FindFirstChild("Camera_" .. cameraType)
	end

	if not cameraNode then
		cameraNode = nodesFolder:FindFirstChild("Camera")
	end

	if cameraNode then
		local camera = workspace.CurrentCamera
		if camera then
			Utility.Controller:Tween(camera, {
				CFrame = cameraNode.CFrame
			}, 2)
		end
	end
end

--[[ Hotbar Functions ]]
function PhoneController:SetupHotbar()
	local hotbarGui = PlayerGui:FindFirstChild("HotbarGui")
	if not hotbarGui then return end

	hotbarGui.Enabled = true

	local hotBarContainer = hotbarGui:FindFirstChild("hotBarContainer")
	if not hotBarContainer then return end

	self:PopulateHotbar(hotBarContainer)
	self:SetupHotbarInput()
end

function PhoneController:PopulateHotbar(container)
	if not container then return end

	local itemBase = container:FindFirstChild("itemBase")
	if not itemBase then return end

	itemBase.Visible = false

	local equippedItems = {}
	if State.inventory then
		for itemName, isEquipped in pairs(State.inventory) do
			if isEquipped and itemName ~= "Phone" then
				table.insert(equippedItems, itemName)
			end
		end
	end

	for i = 1, #equippedItems do
		local slot = itemBase:Clone()
		slot.Name = "itemSlot" .. i
		slot.Visible = true
		slot.LayoutOrder = i
		slot.Parent = container

		local itemButton = slot:FindFirstChild("itemButton")
		local slotNumberText = slot:FindFirstChild("slotNumberText")

		if slotNumberText then
			slotNumberText.Text = tostring(i)
		end

		if itemButton then
			Utility.Preset.SetupButton(itemButton, {
				sound = true,
				hover = true,
				press = true,
				onClick = function()
					self:ToggleHotbar(i)
				end
			})
		end

		local itemName = equippedItems[i]
		if itemName then
			State.hotbar.slots[i] = {
				toolName = itemName,
				toolData = Modules.Object.Templates.ITEMS[itemName]
			}
			self:UpdateHotbarSlotDisplay(i, itemName, Modules.Object.Templates.ITEMS[itemName])
			State.hotbar.equipped[i] = true
			self:UpdateHotbar(i, true)
		end
	end
end

function PhoneController:SetupHotbarInput()
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end

		local keyCode = input.KeyCode
		local slotNumber = nil

		if keyCode == Enum.KeyCode.One then slotNumber = 1
		elseif keyCode == Enum.KeyCode.Two then slotNumber = 2
		elseif keyCode == Enum.KeyCode.Three then slotNumber = 3
		elseif keyCode == Enum.KeyCode.Four then slotNumber = 4
		elseif keyCode == Enum.KeyCode.Five then slotNumber = 5
		elseif keyCode == Enum.KeyCode.Six then slotNumber = 6
		elseif keyCode == Enum.KeyCode.Seven then slotNumber = 7
		elseif keyCode == Enum.KeyCode.Eight then slotNumber = 8
		elseif keyCode == Enum.KeyCode.Nine then slotNumber = 9
		elseif keyCode == Enum.KeyCode.Zero then slotNumber = 10
		end

		if slotNumber and slotNumber <= HOTBAR_SLOT_LIMIT then
			self:ToggleHotbar(slotNumber)
		end
	end)
end

function PhoneController:ToggleHotbar(slotNumber)
	if not State.hotbar then
		State.hotbar = {
			slots = {},
			equipped = {},
			toggled = {}
		}
	end

	local slotData = State.hotbar.slots[slotNumber]
	if not slotData then return end

	local toolName = slotData.toolName
	local toolData = slotData.toolData

	local isCurrentlyToggled = State.hotbar.toggled[slotNumber] == true
	local equipToCharacter = toolData and toolData.Properties and toolData.Properties.EquipToCharacter == true

	if isCurrentlyToggled then
		State.hotbar.toggled[slotNumber] = false
		State.hotbar.equipped[slotNumber] = false
		self:UpdateHotbar(slotNumber, false, false)

		if equipToCharacter then
			Controllers.Event:FireServer("Phone.Item", { itemName = toolName, itemData = toolData })
		else
			self:UnequipTool(toolName)
		end
	else
		if State.phone.is_open then
			self:ClosePhone()
		end

		for slotNum, _ in pairs(State.hotbar.toggled) do
			local prevSlotData = State.hotbar.slots[slotNum]
			if prevSlotData then
				local prevToolName = prevSlotData.toolName
				local prevToolData = prevSlotData.toolData
				local prevEquipToCharacter = prevToolData and prevToolData.Properties and prevToolData.Properties.EquipToCharacter == true

				if prevEquipToCharacter then
					Controllers.Event:FireServer("Phone.Item", { itemName = prevToolName, itemData = prevToolData })
				else
					self:UnequipTool(prevToolName)
				end
			end

			State.hotbar.toggled[slotNum] = false
			State.hotbar.equipped[slotNum] = false
			self:UpdateHotbar(slotNum, false, false)
		end

		State.hotbar.toggled[slotNumber] = true
		State.hotbar.equipped[slotNumber] = true
		self:UpdateHotbar(slotNumber, true, true)

		if equipToCharacter then
			Controllers.Event:FireServer("Phone.Item", { itemName = toolName, itemData = toolData })
		else
			if State.inventory and State.inventory[toolName] then
				self:EquipTool(toolName)
			else
				if not State.inventory then
					State.inventory = {}
				end
				State.inventory[toolName] = true
				Controllers.Event:FireServer("Phone.Item", { itemName = toolName, itemData = toolData })
			end
		end
	end
end

function PhoneController:UpdateHotbar(slotNumber, isEquipped, isToggled)
	local hotbarGui = PlayerGui:FindFirstChild("HotbarGui")
	if not hotbarGui then return end

	local hotBarContainer = hotbarGui:FindFirstChild("hotBarContainer")
	if not hotBarContainer then return end

	local slot = hotBarContainer:FindFirstChild("itemSlot" .. slotNumber)
	if not slot then return end

	local stroke = slot:FindFirstChildOfClass("UIStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Thickness = 2
		stroke.Parent = slot
	end

	if isToggled then
		stroke.Color = Color3.fromRGB(200, 200, 200)
	else
		stroke.Color = Color3.fromRGB(42, 76, 131)
	end

	local closeButton = slot:FindFirstChild("closeButton")
	if closeButton then
		closeButton.Visible = isToggled
	end
end

function PhoneController:AddTool(toolName, toolData)
	if not State.hotbar then
		State.hotbar = {
			slots = {},
			equipped = {},
			toggled = {}
		}
	end

	local nextSlot = self:FindSlot()
	if not nextSlot then
		warn("Hotbar is full, cannot add tool:", toolName)
		return
	end

	State.hotbar.slots[nextSlot] = {
		toolName = toolName,
		toolData = toolData
	}

	self:CreateHotbarSlot(nextSlot, toolName, toolData)
end

function PhoneController:RemoveTool(toolName)
	if not State.hotbar then return end

	for slotNumber, slotData in pairs(State.hotbar.slots) do
		if slotData.toolName == toolName then
			State.hotbar.slots[slotNumber] = nil
			State.hotbar.equipped[slotNumber] = nil
			State.hotbar.toggled[slotNumber] = nil
			self:ClearHotbarSlot(slotNumber)
			self:ReorganizeHotbar()
			break
		end
	end
end

function PhoneController:FindSlot()
	if not State.hotbar then return 1 end

	for i = 1, HOTBAR_SLOT_LIMIT do
		if not State.hotbar.slots[i] then
			return i
		end
	end
	return nil
end

function PhoneController:EquipTool(toolName)
	local player = Players.LocalPlayer
	if not player or not player.Character then return end

	local humanoid = player.Character:FindFirstChild("Humanoid")
	if not humanoid then return end

	local backpack = player:FindFirstChild("Backpack")
	if not backpack then return end

	local function FindTool()
		local tool = backpack:FindFirstChild(toolName)
		if not tool then
			local normalizedName = string.gsub(toolName, "%s+", "")
			tool = backpack:FindFirstChild(normalizedName)
		end

		if not tool then
			local displayName = string.gsub(toolName, "([A-Z])", " %1")
			displayName = string.gsub(displayName, "^%s+", "")
			tool = backpack:FindFirstChild(displayName)
		end

		if not tool then
			local normalizedName = string.gsub(toolName, "%s+", "")
			for _, child in pairs(backpack:GetChildren()) do
				if child:IsA("Tool") then
					local childName = child.Name:lower()
					local searchName = toolName:lower()
					local normalizedSearchName = normalizedName:lower()
					local displaySearchName = string.gsub(toolName, "([A-Z])", " %1"):gsub("^%s+", ""):lower()

					if childName == searchName or childName == normalizedSearchName or childName == displaySearchName or
						childName:find(searchName) or searchName:find(childName) or childName:find(displaySearchName) then
						tool = child
						break
					end
				end
			end
		end

		return tool
	end

	local tool = FindTool()

	if not tool then
		local maxAttempts = 10
		local attempt = 0
		while not tool and attempt < maxAttempts do
			attempt = attempt + 1
			task.wait(0.1)
			tool = FindTool()
		end
	end

	if tool and tool:IsA("Tool") then
		if State.phone.is_open and Controllers and Controllers.Pose then
			local phoneTool = player.Character:FindFirstChild("Phone")
			if phoneTool and phoneTool:IsA("Tool") then
				Controllers.Pose:StopPose(phoneTool)
			end
		end

		humanoid:EquipTool(tool)
	end
end

function PhoneController:StopAllEmotes()
	local character = LocalPlayer.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end

	local animator = humanoid:FindFirstChild("Animator")
	if not animator then return end

	local customEmotes = Modules.Animation.Assets.Animations.EMOTES
	for _, track in pairs(animator:GetPlayingAnimationTracks()) do
		if track.Name and track.Name ~= "" then
			for emoteKeyName, _ in pairs(customEmotes) do
				if track.Name == emoteKeyName then
					track:Stop()
					break
				end
			end
		end
	end
end

function PhoneController:UnequipAllItems()
	local player = Players.LocalPlayer
	if not player or not player.Character then return end

	local humanoid = player.Character:FindFirstChild("Humanoid")
	if not humanoid then return end

	humanoid:UnequipTools()
end

function PhoneController:UnequipTool(toolName)
	local player = Players.LocalPlayer
	if not player or not player.Character then return end

	local humanoid = player.Character:FindFirstChild("Humanoid")
	if not humanoid then return end

	local backpack = player:FindFirstChild("Backpack")
	if not backpack then return end

	local tool = player.Character:FindFirstChild(toolName)
	if not tool then
		local normalizedName = string.gsub(toolName, "%s+", "")
		tool = player.Character:FindFirstChild(normalizedName)
	end

	if not tool then
		local displayName = string.gsub(toolName, "([A-Z])", " %1")
		displayName = string.gsub(displayName, "^%s+", "")
		tool = player.Character:FindFirstChild(displayName)
	end

	if tool and tool:IsA("Tool") then
		tool.Parent = backpack
	end
end

function PhoneController:CreateHotbarSlot(slotNumber, toolName, toolData)
	if not State.hotbar then
		State.hotbar = {
			slots = {},
			equipped = {},
			toggled = {}
		}
	end

	if not State.hotbar.toggled then
		State.hotbar.toggled = {}
	end

	local hotbarGui = PlayerGui:FindFirstChild("HotbarGui")
	if not hotbarGui then return end

	local hotBarContainer = hotbarGui:FindFirstChild("hotBarContainer")
	if not hotBarContainer then return end

	local itemBase = hotBarContainer:FindFirstChild("itemBase")
	if not itemBase then return end

	local slot = itemBase:Clone()
	slot.Name = "itemSlot" .. slotNumber
	slot.Visible = true
	slot.LayoutOrder = slotNumber
	slot.Parent = hotBarContainer
	hotBarContainer.Visible = true

	local itemButton = slot:FindFirstChild("itemButton")
	local slotNumberText = slot:FindFirstChild("slotNumberText")

	if slotNumberText then
		slotNumberText.Text = tostring(slotNumber)
	end

	if itemButton then
		Utility.Preset.SetupButton(itemButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:ToggleHotbar(slotNumber)
			end
		})

		if toolData and toolData.Defaults and toolData.Defaults.Properties and toolData.Defaults.Properties.ImageId then
			local imageId = toolData.Defaults.Properties.ImageId
			itemButton.Image = "rbxassetid://" .. imageId
			itemButton.BackgroundTransparency = 1
			itemButton.ImageTransparency = 0
		else
			itemButton.Image = ""
			itemButton.BackgroundTransparency = 0
		end
	end

	local closeButton = slot:FindFirstChild("closeButton")
	if closeButton then
		closeButton.Visible = false
		Utility.Preset.SetupButton(closeButton, {
			sound = true,
			hover = true,
			press = true,
			onClick = function()
				self:RemoveTool(toolName)
				Controllers.Event:FireServer("Phone.Item", { itemName = toolName })
			end
		})
	end

	State.hotbar.equipped[slotNumber] = false
	State.hotbar.toggled[slotNumber] = false
	self:UpdateHotbar(slotNumber, false, false)
end

function PhoneController:UpdateHotbarSlotDisplay(slotNumber, toolName, toolData)
	local hotbarGui = PlayerGui:FindFirstChild("HotbarGui")
	if not hotbarGui then return end

	local hotBarContainer = hotbarGui:FindFirstChild("hotBarContainer")
	if not hotBarContainer then return end

	local slot = hotBarContainer:FindFirstChild("itemSlot" .. slotNumber)
	if not slot then return end

	local itemButton = slot:FindFirstChild("itemButton")
	if not itemButton then return end

	if toolData and toolData.Defaults and toolData.Defaults.Properties and toolData.Defaults.Properties.ImageId then
		local imageId = toolData.Defaults.Properties.ImageId
		itemButton.Image = "rbxassetid://" .. imageId
		itemButton.BackgroundTransparency = 1
		itemButton.ImageTransparency = 0
	else
		itemButton.Image = ""
		itemButton.BackgroundTransparency = 0
	end
end

function PhoneController:ReorganizeHotbar()
	if not State.hotbar then return end

	local oldSlots = {}
	for slotNum, slotData in pairs(State.hotbar.slots) do
		table.insert(oldSlots, {
			slotNum = slotNum,
			toolName = slotData.toolName,
			toolData = slotData.toolData,
			equipped = State.hotbar.equipped[slotNum],
			toggled = State.hotbar.toggled[slotNum]
		})
	end

	table.sort(oldSlots, function(a, b)
		return a.slotNum < b.slotNum
	end)

	State.hotbar.slots = {}
	State.hotbar.equipped = {}
	State.hotbar.toggled = {}

	local hotbarGui = PlayerGui:FindFirstChild("HotbarGui")
	if hotbarGui then
		local hotBarContainer = hotbarGui:FindFirstChild("hotBarContainer")
		if hotBarContainer then
			for i = 1, HOTBAR_SLOT_LIMIT do
				local oldSlot = hotBarContainer:FindFirstChild("itemSlot" .. i)
				if oldSlot then
					oldSlot:Destroy()
				end
			end
		end
	end

	for newSlotNum, slotInfo in ipairs(oldSlots) do
		State.hotbar.slots[newSlotNum] = {
			toolName = slotInfo.toolName,
			toolData = slotInfo.toolData
		}
		State.hotbar.equipped[newSlotNum] = slotInfo.equipped or false
		State.hotbar.toggled[newSlotNum] = slotInfo.toggled or false

		self:CreateHotbarSlot(newSlotNum, slotInfo.toolName, slotInfo.toolData)

		if slotInfo.toggled then
			self:UpdateHotbar(newSlotNum, slotInfo.equipped, slotInfo.toggled)
		end
	end
end

function PhoneController:UpdateSlotNumbers()
	local hotbarGui = PlayerGui:FindFirstChild("HotbarGui")
	if not hotbarGui then return end

	local hotBarContainer = hotbarGui:FindFirstChild("hotBarContainer")
	if not hotBarContainer then return end

	local currentSlotNumber = 1
	for i = 1, HOTBAR_SLOT_LIMIT do
		local slot = hotBarContainer:FindFirstChild("itemSlot" .. i)
		if slot then
			local slotNumberText = slot:FindFirstChild("slotNumberText")
			if slotNumberText then
				slotNumberText.Text = tostring(currentSlotNumber)
			end
			currentSlotNumber = currentSlotNumber + 1
		end
	end
end

function PhoneController:ClearHotbarSlot(slotNumber)
	local hotbarGui = PlayerGui:FindFirstChild("HotbarGui")
	if not hotbarGui then return end

	local hotBarContainer = hotbarGui:FindFirstChild("hotBarContainer")
	if not hotBarContainer then return end

	local slot = hotBarContainer:FindFirstChild("itemSlot" .. slotNumber)
	if not slot then return end

	slot:Destroy()
end

return PhoneController
