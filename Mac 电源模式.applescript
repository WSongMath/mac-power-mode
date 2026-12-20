use AppleScript version "2.4"
use scripting additions

property appTitle : "Mac 电源模式"

on shellScriptPath()
	return POSIX path of (path to resource "mac-power-mode.sh")
end shellScriptPath

on scriptCommand(arg)
	return quoted form of (my shellScriptPath()) & " " & arg
end scriptCommand

on getStatus()
	try
		set cmdText to my scriptCommand("status")
		return do shell script cmdText
	on error errMsg number errNum
		return "读取状态失败：" & errMsg & " (" & errNum & ")"
	end try
end getStatus

on getCurrentMode()
	try
		set cmdText to my scriptCommand("current-mode")
		return do shell script cmdText
	on error
		return "未知"
	end try
end getCurrentMode

on applyMode(mode)
	try
		set cmdText to my scriptCommand(mode)
		do shell script cmdText with administrator privileges
		return true
	on error errMsg number errNum
		if errNum is not -128 then
			display dialog "设置失败：" & return & errMsg buttons {"好"} default button 1 with icon stop with title appTitle
		end if
		return false
	end try
end applyMode

on showStatus()
	display dialog (my getStatus()) buttons {"关闭"} default button 1 with title appTitle
end showStatus

on confirmRisky()
	try
		display dialog "警告：开启后即使合上盖子 Mac 也不会睡眠，Wi‑Fi 保持连接。" & return & return & "MacBook Air 无风扇，合盖放在包里会积热，且电池会持续耗电。" & return & "建议只在合盖放桌面、短时间运行时使用。" & return & return & "确定要开启「合盖不休眠」吗？" buttons {"取消", "继续"} default button "继续" cancel button "取消" with icon caution with title appTitle
		return true
	on error number -128
		return false
	end try
end confirmRisky

on run
	repeat
		set modeLabel to my getCurrentMode()
		set choiceItems to {"合盖休眠（恢复合盖自动睡眠）", "合盖不休眠（强制保持运行）", "电池锁屏保持联网（合盖仍睡眠）", "恢复默认（初始睡眠设置）", "查看当前状态", "退出"}
		try
			set userChoice to choose from list choiceItems with title appTitle with prompt "当前模式：" & modeLabel & return & "修改设置时需要管理员密码。" default items {"查看当前状态"} OK button name "执行" cancel button name "退出"
		on error number -128
			exit repeat
		end try
		if userChoice is false then exit repeat
		set choice to item 1 of userChoice

		if choice is "查看当前状态" then
			my showStatus()
		else if choice is "合盖休眠（恢复合盖自动睡眠）" then
			if my applyMode("lid-sleep") then
				display dialog "已恢复：合盖会进入睡眠。" & return & return & (my getStatus()) buttons {"好"} default button 1 with title appTitle
			end if
		else if choice is "合盖不休眠（强制保持运行）" then
			if my confirmRisky() then
				if my applyMode("lid-awake") then
					display dialog "已开启：合盖不休眠。" & return & return & (my getStatus()) & return & return & "用完请回来选择「合盖休眠」或「恢复默认」关闭；重启后仍会保持。" buttons {"好"} default button 1 with title appTitle
				end if
			end if
		else if choice is "电池锁屏保持联网（合盖仍睡眠）" then
			if my applyMode("battery-keep") then
				display dialog "已设置：电池模式下锁屏保持联网，合盖仍会自动睡眠。" & return & return & (my getStatus()) buttons {"好"} default button 1 with title appTitle
			end if
		else if choice is "恢复默认（初始睡眠设置）" then
			if my applyMode("default") then
				display dialog "已恢复默认睡眠设置：" & return & "电池 sleep=1, displaysleep=30；插电 sleep=0, displaysleep=0；合盖休眠。" & return & return & (my getStatus()) buttons {"好"} default button 1 with title appTitle
			end if
		end if
	end repeat
end run
