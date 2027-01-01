// Preferences dialog
var $ev : Integer:=Form event code
Case of
	: ($ev=On Load)
		Form.prefsMgr:=cs.PreferencesManager.new()
		Form.prefs:=Form.prefsMgr.load()
		Form.operatorName:=String(Form.prefs.operatorName)
		Form.operatorRole:=String(Form.prefs.operatorRole)
		Form.academyDateISO:=String(Form.prefs.academyDateISO)
	: ($ev=On Clicked)
		var $btn : Text:=OBJECT Get name(Object current)
		Case of
			: ($btn="BtnSavePrefs")
				Form.prefs.operatorName:=String(Form.operatorName)
				Form.prefs.operatorRole:=String(Form.operatorRole)
				Form.prefs.academyDateISO:=String(Form.academyDateISO)
				Form.prefsMgr.save(Form.prefs)
				Form.prefsMgr.applyColorScheme(Form.prefs)
				ACCEPT
			: ($btn="BtnClosePrefs")
				CANCEL
		End case
End case
