//%attributes = {"invisible":true}
#DECLARE($form : Object)
var $step : Object:=$form.tutorial.getStep(Num($form.stepIndex))
$form.stepIndex:=Num($step.index)
$form.stepTitle:=String($step.title)
$form.stepCount:="Step "+String(Num($step.index)+1)+" of "+String($form.tutorial.getStepCount())
$form.stepSummary:=String($step.summary)
$form.stepHint:=String($step.actionHint)
If ($form.stepStatus=Null)
	$form.stepStatus:=""
End if
