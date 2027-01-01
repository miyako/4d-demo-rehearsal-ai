// Guided tutorial
var $ev : Integer:=Form event code
Case of
	: ($ev=On Load)
		Form.tutorial:=cs.TutorialController.new()
		Form.prefs:=cs.PreferencesManager.new().load()
		Form.stepIndex:=Num(Form.prefs.tutorialStep)
		Rehearsal_ShowTutorialStep(Form)
	: ($ev=On Clicked)
		var $btn : Text:=OBJECT Get name(Object current)
		var $actor : Text:=String(Form.prefs.operatorName)
		Case of
			: ($btn="BtnTutBack")
				Form.stepIndex:=Num(Form.stepIndex)-1
				Rehearsal_ShowTutorialStep(Form)
			: ($btn="BtnTutNext")
				Form.stepIndex:=Num(Form.stepIndex)+1
				Rehearsal_ShowTutorialStep(Form)
			: ($btn="BtnTutApply")
				var $res : Object:=Form.tutorial.applyStep(Num(Form.stepIndex); $actor)
				Form.stepStatus:=Bool($res.success) ? "Done." : String($res.error)
			: ($btn="BtnTutClose")
				Form.tutorial.saveProgress(Num(Form.stepIndex))
				ACCEPT
		End case
End case
