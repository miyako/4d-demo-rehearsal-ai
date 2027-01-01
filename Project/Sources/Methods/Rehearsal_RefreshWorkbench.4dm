//%attributes = {"invisible":true}
#DECLARE($form : Object)
If ($form.vm=Null)
	$form.vm:=cs.WorkbenchViewModel.new()
End if
$form.vm.bind($form)
