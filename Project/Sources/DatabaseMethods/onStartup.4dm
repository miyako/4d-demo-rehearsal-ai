// Database startup — headless-safe, idempotent seeding
var $prefsMgr : cs.PreferencesManager:=cs.PreferencesManager.new()
var $prefs : Object:=$prefsMgr.load()
$prefsMgr.applyColorScheme($prefs)
cs.DemoDataSeeder.new().ensureSeeded()
var $appInfo : Object:=Application info
If (Not(Bool($appInfo.headless)))
	SET MENU BAR(1)
	var $pid : Integer:=New process("Rehearsal_RunWorkbench"; 0; "Rehearsal Desk"; 1)
End if
