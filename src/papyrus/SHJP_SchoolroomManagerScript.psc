Scriptname SHJP_SchoolroomManagerScript extends Quest
{ Sam's Horizon Jobs Pack schoolroom management

  Manages school attendance for child settlers.

  SPDX-FileCopyrightText: 2026 Samantha Quinones <ieatkillerbees@gmail.com>
  SPDX-License-Identifier: MIT
}

; props
WorkshopParentScript Property WorkshopParent Auto Const Mandatory
Keyword Property WorkshopLinkWorkKeyword Auto Const Mandatory
Form Property SchoolteacherStationBase Auto Const Mandatory
Form[] Property SchoolroomDeskBases Auto Const Mandatory
Keyword Property SchoolroomDeskKeyword Auto Const Mandatory
ReferenceAlias Property SchoolroomStudentAlias Auto Const Mandatory
Keyword Property SchoolroomStationKeyword Auto Const Mandatory
ReferenceAlias Property SchoolroomTravelAlias Auto Const Mandatory
ReferenceAlias Property SchoolroomFallbackAlias Auto Const Mandatory
ReferenceAlias Property SchoolroomTeacherAlias Auto Const Mandatory

; settings
Float Property DiscoveryRadius = 1024.0 Auto Const
Float Property RetryInterval = 5.0 Auto Const

; state
Actor[] seatStudents
ObjectReference[] seatDesks
WorkshopScript[] seatWorkshops
ObjectReference[] seatStations
Int[] seatPhases
Float[] seatDeadlines
Actor[] teachers
ObjectReference[] teacherStations
WorkshopScript[] teacherWorkshops
WorkshopScript[] retryWorkshops
Bool bRetryScheduled
Bool bReconciling
Bool bReconcileQueued
Float nextSchoolReconcile

; events
Event OnQuestInit()
	RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
	Initialize()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
	Initialize()
EndEvent

Event OnTimer(Int aiTimerID)
	If aiTimerID == 0
		Initialize()
	ElseIf aiTimerID == 1
		RetryWorkshops()
	ElseIf aiTimerID == 2
		Reconcile()
	ElseIf aiTimerID == 3
		TickSchool()
	EndIf
EndEvent

Event OnTimerGameTime(Int aiTimerID)
	If aiTimerID == 0
		Reconcile()
		ScheduleSchoolBoundary()
	EndIf
EndEvent

Event Actor.OnSit(Actor akSender, ObjectReference akFurniture)
	Debug.Trace("SHJP school seating: child=" + akSender + " sat=" + akFurniture)
	Int index = seatStudents.Find(akSender)
	If index < 0
		Debug.Trace("SHJP school teacher sat: teacher=" + akSender + " furniture=" + akFurniture)
		Return
	EndIf
	If seatDesks[index] && seatDesks[index] == akFurniture
		Bool wasTravelling = seatPhases[index] == 1
		If wasTravelling
			SchoolroomTravelAlias.RemoveFromRef(akSender)
			SchoolroomStudentAlias.ApplyToRef(akSender)
		EndIf
		seatPhases[index] = 2
		seatDeadlines[index] = 0.0
		If wasTravelling
			akSender.EvaluatePackage()
		EndIf
	EndIf
EndEvent

Event Actor.OnGetUp(Actor akSender, ObjectReference akFurniture)
	Debug.Trace("SHJP school seating: child=" + akSender + " gotUp=" + akFurniture)
	Int index = seatStudents.Find(akSender)
	If index < 0
		Debug.Trace("SHJP school teacher gotUp: teacher=" + akSender + " furniture=" + akFurniture)
		Return
	EndIf
	If seatDesks[index] == akFurniture && seatPhases[index] == 2
		seatDeadlines[index] = Utility.GetCurrentRealTime() + 30.0
	EndIf
EndEvent

Event WorkshopParentScript.WorkshopObjectBuilt(WorkshopParentScript akSender, Var[] akArgs)
	ReconcileEventWorkshop(akArgs)
EndEvent

Event WorkshopParentScript.WorkshopObjectMoved(WorkshopParentScript akSender, Var[] akArgs)
	ReconcileEventWorkshop(akArgs)
EndEvent

Event WorkshopParentScript.WorkshopObjectDestroyed(WorkshopParentScript akSender, Var[] akArgs)
	ReconcileEventWorkshop(akArgs)
EndEvent

Event WorkshopParentScript.WorkshopActorAssignedToWork(WorkshopParentScript akSender, Var[] akArgs)
	ReconcileEventWorkshop(akArgs)
EndEvent

Event WorkshopParentScript.WorkshopActorUnassigned(WorkshopParentScript akSender, Var[] akArgs)
	ReconcileEventWorkshop(akArgs)
EndEvent

Event WorkshopParentScript.WorkshopAddActor(WorkshopParentScript akSender, Var[] akArgs)
	If akArgs && akArgs.Length > 1 && IsSchoolTime()
		WorkshopScript workshop = WorkshopParent.GetWorkshop(akArgs[1] as Int)
		If workshop
			QueueWorkshopRetry(workshop)
		EndIf
	EndIf
EndEvent

; lifecycle
Function Initialize()
	If !WorkshopParent || !WorkshopParent.Initialized
		Debug.Trace("SHJP school discovery: waiting for WorkshopParent")
		StartTimer(RetryInterval, 0)
		Return
	EndIf

	CancelTimer(0)
	If !seatStudents
		seatStudents = new Actor[0]
		seatDesks = new ObjectReference[0]
		seatWorkshops = new WorkshopScript[0]
		seatStations = new ObjectReference[0]
	EndIf
	If !seatPhases
		seatPhases = new Int[0]
		seatDeadlines = new Float[0]
		Int i = 0
		While i < seatStudents.Length
			seatPhases.Add(2)
			seatDeadlines.Add(Utility.GetCurrentRealTime() + 30.0)
			i += 1
		EndWhile
	EndIf
	If !teachers
		teachers = new Actor[0]
		teacherStations = new ObjectReference[0]
		teacherWorkshops = new WorkshopScript[0]
	EndIf
	CancelTimer(1)
	retryWorkshops = new WorkshopScript[0]
	bRetryScheduled = false
	bReconciling = false
	bReconcileQueued = false
	RegisterForCustomEvent(WorkshopParent, "WorkshopObjectBuilt")
	RegisterForCustomEvent(WorkshopParent, "WorkshopObjectMoved")
	RegisterForCustomEvent(WorkshopParent, "WorkshopObjectDestroyed")
	RegisterForCustomEvent(WorkshopParent, "WorkshopActorAssignedToWork")
	RegisterForCustomEvent(WorkshopParent, "WorkshopActorUnassigned")
	RegisterForCustomEvent(WorkshopParent, "WorkshopAddActor")
	Debug.Trace("SHJP school discovery: initialized; radius=" + DiscoveryRadius)
	ReleaseAll()
	Reconcile()
	ScheduleSchoolBoundary()
	nextSchoolReconcile = Utility.GetCurrentRealTime() + 60.0
	StartTimer(10.0, 3)
EndFunction

Bool Function IsSchoolTime()
	Float now = Utility.GetCurrentGameTime()
	Float hour = (now - (now as Int)) * 24.0
	Return hour >= 8.0 && hour < 16.0
EndFunction

Function ScheduleSchoolBoundary()
	Float now = Utility.GetCurrentGameTime()
	Float hour = (now - (now as Int)) * 24.0
	Float delay = 8.0 - hour
	If hour >= 8.0 && hour < 16.0
		delay = 16.0 - hour
	ElseIf hour >= 16.0
		delay = 32.0 - hour
	EndIf
	CancelTimerGameTime(0)
	StartTimerGameTime(delay, 0)
EndFunction

Function Reconcile()
	If bReconciling
		bReconcileQueued = true
		Return
	EndIf
	bReconciling = true
	If IsSchoolTime()
		ReconcileWorkshops()
	Else
		ReleaseAll()
	EndIf
	bReconciling = false
	If bReconcileQueued
		bReconcileQueued = false
		StartTimer(2.0, 2)
	EndIf
EndFunction

Function ReconcileEventWorkshop(Var[] akArgs)
	If !IsSchoolTime()
		Return
	EndIf
	If akArgs && akArgs.Length > 1
		WorkshopScript workshop = akArgs[1] as WorkshopScript
		If workshop
			If bReconciling
				bReconcileQueued = true
				Return
			EndIf
			bReconciling = true
			ReconcileWorkshop(workshop)
			bReconciling = false
			If bReconcileQueued
				bReconcileQueued = false
				StartTimer(2.0, 2)
			EndIf
		EndIf
	EndIf
EndFunction

Function QueueWorkshopRetry(WorkshopScript workshop)
	If retryWorkshops.Find(workshop) < 0
		retryWorkshops.Add(workshop)
	EndIf
	If !bRetryScheduled
		bRetryScheduled = true
		StartTimer(15.0, 1)
	EndIf
EndFunction

Function RetryWorkshops()
	WorkshopScript[] pending = retryWorkshops
	retryWorkshops = new WorkshopScript[0]
	bRetryScheduled = false
	Int i = 0
	While i < pending.Length
		WorkshopScript workshop = pending[i]
		If workshop
			If bReconciling
				QueueWorkshopRetry(workshop)
			Else
				bReconciling = true
				ReconcileWorkshop(workshop)
				bReconciling = false
			EndIf
		EndIf
		i += 1
	EndWhile
	If bReconcileQueued
		bReconcileQueued = false
		StartTimer(2.0, 2)
	EndIf
EndFunction

Function ReconcileWorkshops()
	Int i = 0
	While i < WorkshopParent.Workshops.Length
		WorkshopScript workshop = WorkshopParent.Workshops[i]
		If workshop
			ReconcileWorkshop(workshop)
		EndIf
		i += 1
	EndWhile
EndFunction

Function ReconcileWorkshop(WorkshopScript workshop)
	ObjectReference[] resources = WorkshopParent.GetResourceObjects(workshop, WorkshopParent.WorkshopResourceObject, 0)
	ObjectReference station = None
	Int i = 0
	While i < resources.Length && !station
		ObjectReference candidate = resources[i]
		If candidate && candidate.GetBaseObject() == SchoolteacherStationBase && !candidate.IsDisabled() && !candidate.IsDestroyed()
			station = candidate
		EndIf
		i += 1
	EndWhile

	If !station
		; An unloaded station may be absent from discovery; preserve its tracked participants.
		ReleaseWorkshopSeats(workshop, false)
		ReleaseWorkshopTeacher(workshop, false)
		Return
	EndIf

	WorkshopObjectScript stationObject = station as WorkshopObjectScript
	Actor teacher = None
	If stationObject
		teacher = stationObject.GetAssignedActor()
	EndIf
	If !teacher || teacher.IsDead()
		ReleaseWorkshopSeats(workshop, true)
		ReleaseWorkshopTeacher(workshop, true)
	ElseIf station.Is3DLoaded()
		EnsureTeacher(workshop, station, teacher)
		ReconcileSeats(workshop, station)
	EndIf
EndFunction

Function ReconcileSeats(WorkshopScript workshop, ObjectReference station)
	ObjectReference[] actors = WorkshopParent.GetWorkshopActors(workshop)
	ObjectReference[] desks = new ObjectReference[0]
	Int deskBaseIndex = 0
	While deskBaseIndex < SchoolroomDeskBases.Length
		ObjectReference[] foundDesks = station.FindAllReferencesOfType(SchoolroomDeskBases[deskBaseIndex], DiscoveryRadius)
		Int foundIndex = 0
		While foundIndex < foundDesks.Length
			desks.Add(foundDesks[foundIndex])
			foundIndex += 1
		EndWhile
		deskBaseIndex += 1
	EndWhile
	Int i = seatStudents.Length - 1
	While i >= 0
		If seatWorkshops[i] == workshop
			Actor student = seatStudents[i]
			ObjectReference desk = seatDesks[i]
			If !student || student.IsDead() || actors.Find(student) < 0 || seatStations[i] != station
				ReleaseSeat(i)
			ElseIf desk && (desk.IsDisabled() || desk.IsDestroyed() || (desk.Is3DLoaded() && desks.Find(desk) < 0))
				SetFallback(i, "desk removed")
			EndIf
		EndIf
		i -= 1
	EndWhile

	i = 0
	While i < actors.Length
		Actor student = actors[i] as Actor
		If student && student.IsChild() && !student.IsDead() && teachers.Find(student) < 0
			Int index = seatStudents.Find(student)
			If index < 0
				index = AddStudent(student, workshop, station)
			EndIf
			If seatPhases[index] == 0 && Utility.GetCurrentRealTime() >= seatDeadlines[index] && !student.IsInCombat() && !student.IsInScene()
				ObjectReference desk = FindAvailableDesk(desks, workshop)
				If desk
					AssignSeat(index, desk)
				Else
					seatDeadlines[index] = Utility.GetCurrentRealTime() + 60.0
				EndIf
			EndIf
		EndIf
		i += 1
	EndWhile
EndFunction

ObjectReference Function FindAvailableDesk(ObjectReference[] desks, WorkshopScript workshop)
	Int i = 0
	While i < desks.Length
		ObjectReference desk = desks[i]
		WorkshopObjectScript deskObject = desk as WorkshopObjectScript
		If deskObject && deskObject.workshopID == workshop.GetWorkshopID() && !desk.IsDisabled() && !desk.IsDestroyed() && seatDesks.Find(desk) < 0 && !desk.IsFurnitureInUse()
			Return desk
		EndIf
		i += 1
	EndWhile
	Return None
EndFunction

Int Function AddStudent(Actor student, WorkshopScript workshop, ObjectReference station)
	seatStudents.Add(student)
	seatDesks.Add(None)
	seatWorkshops.Add(workshop)
	seatStations.Add(station)
	seatPhases.Add(0)
	seatDeadlines.Add(0.0)
	student.SetLinkedRef(station, SchoolroomStationKeyword)
	SchoolroomFallbackAlias.ApplyToRef(student)
	RegisterForRemoteEvent(student, "OnSit")
	RegisterForRemoteEvent(student, "OnGetUp")
	student.EvaluatePackage()
	Debug.Trace("SHJP school attendance: child=" + student + " station=" + station + " fallback")
	Return seatStudents.Length - 1
EndFunction

Function AssignSeat(Int index, ObjectReference desk)
	Actor student = seatStudents[index]
	seatDesks[index] = desk
	seatPhases[index] = 1
	seatDeadlines[index] = Utility.GetCurrentRealTime() + 90.0
	SchoolroomFallbackAlias.RemoveFromRef(student)
	student.SetLinkedRef(desk, SchoolroomDeskKeyword)
	SchoolroomTravelAlias.ApplyToRef(student)
	student.EvaluatePackage()
	Debug.Trace("SHJP school seating: travel child=" + student + " desk=" + desk + " workshop=" + seatWorkshops[index])
EndFunction

Function SetFallback(Int index, String reason)
	Actor student = seatStudents[index]
	ObjectReference desk = seatDesks[index]
	SchoolroomTravelAlias.RemoveFromRef(student)
	SchoolroomStudentAlias.RemoveFromRef(student)
	If student.GetLinkedRef(SchoolroomDeskKeyword) == desk
		student.SetLinkedRef(None, SchoolroomDeskKeyword)
	EndIf
	seatDesks[index] = None
	seatPhases[index] = 0
	seatDeadlines[index] = Utility.GetCurrentRealTime() + 60.0
	SchoolroomFallbackAlias.ApplyToRef(student)
	student.EvaluatePackage()
	Debug.Trace("SHJP school seating: fallback child=" + student + " desk=" + desk + " reason=" + reason)
EndFunction

Function EnsureTeacher(WorkshopScript workshop, ObjectReference station, Actor teacher)
	Int index = teacherWorkshops.Find(workshop)
	If index >= 0 && (teachers[index] != teacher || teacherStations[index] != station)
		ReleaseTeacher(index)
		index = -1
	EndIf
	If index < 0
		teachers.Add(teacher)
		teacherStations.Add(station)
		teacherWorkshops.Add(workshop)
		teacher.SetLinkedRef(station, SchoolroomStationKeyword)
		teacher.SetLinkedRef(station, WorkshopLinkWorkKeyword)
		SchoolroomTeacherAlias.ApplyToRef(teacher)
		RegisterForRemoteEvent(teacher, "OnSit")
		RegisterForRemoteEvent(teacher, "OnGetUp")
		teacher.EvaluatePackage()
		Debug.Trace("SHJP school: teacher=" + teacher + " station=" + station + " workshop=" + workshop)
	EndIf
EndFunction

Function ReleaseTeacher(Int index)
	Actor teacher = teachers[index]
	ObjectReference station = teacherStations[index]
	If teacher
		UnregisterForRemoteEvent(teacher, "OnSit")
		UnregisterForRemoteEvent(teacher, "OnGetUp")
		SchoolroomTeacherAlias.RemoveFromRef(teacher)
		If teacher.GetLinkedRef(SchoolroomStationKeyword) == station
			teacher.SetLinkedRef(None, SchoolroomStationKeyword)
		EndIf
		teacher.EvaluatePackage()
	EndIf
	Debug.Trace("SHJP school: released teacher=" + teacher + " station=" + station)
	teachers.Remove(index)
	teacherStations.Remove(index)
	teacherWorkshops.Remove(index)
EndFunction

Function ReleaseWorkshopTeacher(WorkshopScript workshop, Bool forceRelease)
	Int index = teacherWorkshops.Find(workshop)
	If index >= 0 && (forceRelease || !teacherStations[index] || teacherStations[index].Is3DLoaded())
		ReleaseTeacher(index)
	EndIf
EndFunction

Function ReleaseAll()
	While seatStudents.Length > 0
		ReleaseSeat(seatStudents.Length - 1)
	EndWhile
	While teachers.Length > 0
		ReleaseTeacher(teachers.Length - 1)
	EndWhile
EndFunction

Function TickSchool()
	If !IsSchoolTime()
		If seatStudents.Length > 0 || teachers.Length > 0
			ReleaseAll()
		EndIf
		StartTimer(30.0, 3)
		Return
	EndIf

	Float now = Utility.GetCurrentRealTime()
	Int i = 0
	While i < seatStudents.Length
		Actor student = seatStudents[i]
		ObjectReference desk = seatDesks[i]
		If student && desk && student.Is3DLoaded() && desk.Is3DLoaded()
			If student.IsInCombat() || student.IsInScene()
				If seatDeadlines[i] > 0.0
					seatDeadlines[i] = now + 90.0
				EndIf
			ElseIf seatPhases[i] == 1 && student.GetDistance(desk) <= 150.0
				SchoolroomTravelAlias.RemoveFromRef(student)
				SchoolroomStudentAlias.ApplyToRef(student)
				seatPhases[i] = 2
				seatDeadlines[i] = now + 30.0
				student.EvaluatePackage()
				Debug.Trace("SHJP school seating: sit child=" + student + " desk=" + desk + " distance=" + student.GetDistance(desk))
				LogSeatState()
			ElseIf seatDeadlines[i] > 0.0 && now >= seatDeadlines[i]
				Int sitState = student.GetSitState()
				LogSeatState()
				If seatPhases[i] == 2 && sitState == 3
					seatDeadlines[i] = 0.0
					Debug.Trace("SHJP school seating: sit confirmed child=" + student + " desk=" + desk + " sitState=" + sitState)
				ElseIf seatPhases[i] == 2 && sitState == 2
					seatDeadlines[i] = now + 60.0
					Debug.Trace("SHJP school seating: sit pending child=" + student + " desk=" + desk + " sitState=" + sitState + " deadline extended")
				Else
					Debug.Trace("SHJP school seating: timeout child=" + student + " desk=" + desk + " phase=" + seatPhases[i] + " package=" + student.GetCurrentPackage() + " sitState=" + sitState + " distance=" + student.GetDistance(desk) + " occupiedOrReserved=" + desk.IsFurnitureInUse())
					SetFallback(i, "travel or sit timeout")
				EndIf
			EndIf
		ElseIf seatDeadlines[i] > 0.0
			seatDeadlines[i] = now + 90.0
		EndIf
		i += 1
	EndWhile

	If now >= nextSchoolReconcile && !bReconciling
		nextSchoolReconcile = now + 60.0
		bReconciling = true
		i = teacherWorkshops.Length - 1
		While i >= 0
			WorkshopScript workshop = teacherWorkshops[i]
			If workshop
				ReconcileWorkshop(workshop)
			EndIf
			i -= 1
		EndWhile
		Location playerLocation = Game.GetPlayer().GetCurrentLocation()
		If playerLocation
			WorkshopScript localWorkshop = WorkshopParent.GetWorkshopFromLocation(playerLocation)
			If localWorkshop && teacherWorkshops.Find(localWorkshop) < 0
				ReconcileWorkshop(localWorkshop)
			EndIf
		EndIf
		bReconciling = false
		If bReconcileQueued
			bReconcileQueued = false
			StartTimer(2.0, 2)
		EndIf
	EndIf
	StartTimer(10.0, 3)
EndFunction

Function LogSeatState()
	Int i = 0
	While i < seatStudents.Length
		Actor student = seatStudents[i]
		ObjectReference desk = seatDesks[i]
		If student && desk
			Debug.Trace("SHJP school seating snapshot: gameTime=" + Utility.GetCurrentGameTime() + " child=" + student + " desk=" + desk + " linkedDesk=" + student.GetLinkedRef(SchoolroomDeskKeyword) + " currentPackage=" + student.GetCurrentPackage() + " distance=" + student.GetDistance(desk) + " sitState=" + student.GetSitState() + " combat=" + student.IsInCombat() + " scene=" + student.IsInScene() + " childLoaded=" + student.Is3DLoaded() + " deskLoaded=" + desk.Is3DLoaded() + " occupiedOrReserved=" + desk.IsFurnitureInUse() + " occupied=" + desk.IsFurnitureInUse(true))
		EndIf
		i += 1
	EndWhile
EndFunction

Function ReleaseSeat(Int index)
	Actor student = seatStudents[index]
	ObjectReference desk = seatDesks[index]
	If student
		UnregisterForRemoteEvent(student, "OnSit")
		UnregisterForRemoteEvent(student, "OnGetUp")
		SchoolroomStudentAlias.RemoveFromRef(student)
		SchoolroomTravelAlias.RemoveFromRef(student)
		SchoolroomFallbackAlias.RemoveFromRef(student)
		If student.GetLinkedRef(SchoolroomDeskKeyword) == desk
			student.SetLinkedRef(None, SchoolroomDeskKeyword)
		EndIf
		If student.GetLinkedRef(SchoolroomStationKeyword) == seatStations[index]
			student.SetLinkedRef(None, SchoolroomStationKeyword)
		EndIf
		student.EvaluatePackage()
	EndIf
	Debug.Trace("SHJP school seating: released child=" + student + " desk=" + desk)
	seatStudents.Remove(index)
	seatDesks.Remove(index)
	seatWorkshops.Remove(index)
	seatStations.Remove(index)
	seatPhases.Remove(index)
	seatDeadlines.Remove(index)
EndFunction

Function ReleaseWorkshopSeats(WorkshopScript workshop, Bool forceRelease)
	Int i = seatStudents.Length - 1
	While i >= 0
		If seatWorkshops[i] == workshop && (forceRelease || !seatStations[i] || seatStations[i].Is3DLoaded())
			ReleaseSeat(i)
		EndIf
		i -= 1
	EndWhile
EndFunction

Int Function CountChildren(WorkshopScript workshop)
	Int childCount = 0
	ObjectReference[] actors = WorkshopParent.GetWorkshopActors(workshop)

	Int i = 0
	While i < actors.Length
		Actor candidate = actors[i] as Actor
		If candidate && candidate.IsChild()
			childCount += 1
			Debug.Trace("SHJP school discovery: workshop=" + workshop + " child=" + candidate + " dead=" + candidate.IsDead())
		EndIf
		i += 1
	EndWhile

	Return childCount
EndFunction

Int Function CountDesks(WorkshopScript workshop)
	Int deskCount = 0
	ObjectReference[] resources = WorkshopParent.GetResourceObjects(workshop, WorkshopParent.WorkshopResourceObject, 0)

	Int i = 0
	While i < resources.Length
		If IsSchoolroomDesk(resources[i])
			deskCount += 1
		EndIf
		i += 1
	EndWhile

	Return deskCount
EndFunction

Function LogNearbyDesks(ObjectReference station, WorkshopScript workshop)
	Int i = 0
	While i < SchoolroomDeskBases.Length
		ObjectReference[] desks = station.FindAllReferencesOfType(SchoolroomDeskBases[i], DiscoveryRadius)
		Debug.Trace("SHJP school discovery: station=" + station + " deskBase=" + SchoolroomDeskBases[i] + " nearbyLoaded=" + desks.Length)
		Int j = 0
		While j < desks.Length
			ObjectReference desk = desks[j]
			If desk
				WorkshopObjectScript deskObject = desk as WorkshopObjectScript
				Int deskWorkshopID = -1
				If deskObject
					deskWorkshopID = deskObject.workshopID
				EndIf
				Debug.Trace("SHJP school discovery: desk=" + desk + " workshopID=" + deskWorkshopID + " expectedWorkshopID=" + workshop.GetWorkshopID() + " distance=" + station.GetDistance(desk) + " occupiedOrReserved=" + desk.IsFurnitureInUse() + " occupied=" + desk.IsFurnitureInUse(true))
			EndIf
			j += 1
		EndWhile
		i += 1
	EndWhile
EndFunction

Bool Function IsSchoolroomDesk(ObjectReference reference)
	If !reference
		Return false
	EndIf

	Return SchoolroomDeskBases.Find(reference.GetBaseObject()) >= 0
EndFunction