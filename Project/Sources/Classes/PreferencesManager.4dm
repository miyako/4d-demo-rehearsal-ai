Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function getPreferencesFile() : 4D.File
	var $dir : 4D.Folder:=Folder(fk user preferences folder).folder("NorthbankRehearsal")
	If (Not($dir.exists))
		$dir.create()
	End if
	return $dir.file("preferences.json")
	
Function getDefaults() : Object
	return New object(\
		"colorScheme"; "system"; \
		"themeName"; "Brass Desk"; \
		"accentColor"; "#C6A36A"; \
		"density"; "comfortable"; \
		"defaultPage"; 1; \
		"operatorName"; "School administrator"; \
		"operatorRole"; "Administrator"; \
		"academyDateISO"; "2027-01-19"; \
		"useSystemDate"; False; \
		"tutorialStep"; 0; \
		"savedSearches"; New collection(New object("name"; "Helena Voss"; "queryText"; "Helena")); \
		"searchHistory"; New collection\
	)
	
Function load() : Object
	var $prefs : Object:=This.getDefaults()
	var $f : 4D.File:=This.getPreferencesFile()
	If ($f.exists)
		Try
			var $raw : Variant:=JSON Parse($f.getText("UTF-8"))
			If (Value type($raw)=Is object)
				var $k : Text
				For each ($k; $raw)
					$prefs[$k]:=$raw[$k]
				End for each
			End if
		Catch
		End try
	End if
	return $prefs
	
Function save($prefs : Object) : Boolean
	Try
		This.getPreferencesFile().setText(JSON Stringify($prefs; *); "UTF-8")
		return True
	Catch
		return False
	End try
	
Function applyColorScheme($prefs : Object)
	var $scheme : Text:=This.util.safeText($prefs.colorScheme)
	If ($scheme="system")
		$scheme:="inherited"
	End if
	If (($scheme#"light") & ($scheme#"dark") & ($scheme#"inherited"))
		$scheme:="inherited"
	End if
	Try
		SET APPLICATION COLOR SCHEME($scheme)
	Catch
	End try
	
Function academyDate($prefs : Object) : Date
	If (Bool($prefs.useSystemDate))
		return Current date
	End if
	var $text : Text:=This.util.safeText($prefs.academyDateISO)
	If (Length($text)>=10)
		return Date(Substring($text; 1; 10))
	End if
	return !2027-01-19!
