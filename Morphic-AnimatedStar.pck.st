'From Cuis7.9 [latest update: #8340] on 12 November 2026 at 8:44:58 am'!
'Description Subclass of Sample01Star with color and step-based animation.'!
!provides: 'Morphic-AnimatedStar' '1.2.0'!
!requires: 'Cuis-Base' '7.3.7256' '7.*.*'!
SystemOrganization addCategory: #'Morphic-AnimatedStar'!


!classDefinition: #AnimatedStar category: #'Morphic-AnimatedStar'!
Sample01Star subclass: #AnimatedStar
	instanceVariableNames: 'color bounceCount isTerminating myDelta pulse'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Morphic-AnimatedStar'!
!classDefinition: 'AnimatedStar class' category: #'Morphic-AnimatedStar'!
AnimatedStar class
	instanceVariableNames: ''!


!AnimatedStar commentStamp: '<historical>'!
I make colored 5 point stars which bounce off walls to change color.

After maxCount bounces, my bubble pops (circular morph + self delete),

Usage:
   AnimatedStar new openInWorld startStepping.
!

!AnimatedStar methodsFor: 'initialization' stamp: 'KenD 12/Nov/2026, 4:41:52 pm (UTC)'!
initialize

	super initialize.
	color := Color random.
	myDelta := 20@30. "point for vector"
	bounceCount := 0.
	pulse := 7 atRandom.
	isTerminating := false.
	! !

!AnimatedStar methodsFor: 'accessing' stamp: 'KenD 31/May/2025, 9:19:29 pm (UTC)'!
color: aColor

	color := aColor! !

!AnimatedStar methodsFor: 'accessing' stamp: 'KenD 31/May/2025, 8:49:26 pm (UTC)'!
maxBounce

	^ 10  "bounce off wall N times"! !

!AnimatedStar methodsFor: 'accessing' stamp: 'KenD 31/May/2025, 9:11:33 pm (UTC)'!
myDelta: aPoint

	myDelta := aPoint ! !

!AnimatedStar methodsFor: 'accessing' stamp: 'KenD 31/May/2025, 9:22:09 pm (UTC)'!
numLiveInstances

	"Answer number of live instances of me.
	 GC is fast enough for this usage."
	
	Smalltalk garbageCollect. "Remove dead instances"
	^ self class allInstances size


! !

!AnimatedStar methodsFor: 'accessing' stamp: 'KenD 29/May/2025, 8:34:56 pm (UTC)'!
radius

	"Since a PlacedMorph has no extent, selecting
	 am AnimatedStar morph shows my scale.  
	 I mostly fit within a circle of radius 100.
	 You can change my scale, but then must  
	 adjust my radius value as well."

	^100! !

!AnimatedStar methodsFor: 'accessing' stamp: 'KenD 29/May/2025, 7:56:17 pm (UTC)'!
stepTime

	^ 60 "millisecondsToNextStep"! !

!AnimatedStar methodsFor: 'accessing' stamp: 'KenD 29/May/2025, 7:50:17 pm (UTC)'!
strokeWidth

	^ 12! !

!AnimatedStar methodsFor: 'drawing' stamp: 'KenD 31/May/2025, 8:43:47 pm (UTC)'!
drawCircle: aCanvas
 
	aCanvas 
		strokeWidth: self strokeWidth 
		color: color 
		fillColor: (color alpha: 0.3) do: [
			aCanvas circleCenter: 0@0 radius: self radius
	]! !

!AnimatedStar methodsFor: 'drawing' stamp: 'KenD 31/May/2025, 8:44:58 pm (UTC)'!
drawOn: aCanvas

	isTerminating 
		ifTrue:  [ self drawCircle: aCanvas ]
	 	ifFalse: [ self drawStarOn:   aCanvas ]! !

!AnimatedStar methodsFor: 'drawing' stamp: 'KenD 31/May/2025, 8:42:40 pm (UTC)'!
drawStarOn: aCanvas
	"A 5 point star -- with local color"

	aCanvas strokeWidth: self strokeWidth color: color do: [
		aCanvas
				moveTo: `(Point rho: 100 theta: 90 degreesToRadians)`;
				lineTo: `(Point rho: 100 theta: (360/5*2+90) degreesToRadians)`;
				lineTo: `(Point rho: 100 theta: (360/5*4+90) degreesToRadians)`;
				lineTo: `(Point rho: 100 theta: (360/5*6+90) degreesToRadians)`;
				lineTo: `(Point rho: 100 theta: (360/5*8+90) degreesToRadians)`;
				lineTo: `(Point rho: 100 theta: 90 degreesToRadians)`.
		].! !

!AnimatedStar methodsFor: 'updating' stamp: 'KenD 12/Nov/2026, 4:43:11 pm (UTC)'!
animateAStep
	"Continue to move in direction or bounce off edge of containing owner"
	| ownerExtent hitWall otherDelta | 
	hitWall := false.
	pulse := (pulse + 1) \\ 2.
	(pulse isZero) ifTrue: [ self rotateBy: 12 ].
	self morphPosition: self morphPosition + myDelta.
	ownerExtent := self owner morphExtent.
	(self morphPosition x <= self radius) "Hit left wall"
		ifTrue: [ 
			hitWall := true.
			self morphPosition: self radius @ (self morphPosition y). 
			myDelta := myDelta x negated @ myDelta y.
			otherDelta := myDelta x @ myDelta y negated.
	].
	(self morphPosition y <= self radius) "Hit top wall"
		ifTrue: [ 
			hitWall := true.
			self morphPosition: (self morphPosition x) @ self radius. 
			myDelta := myDelta x  @  myDelta y negated.
			otherDelta := myDelta x negated @ myDelta y.
	].
	((self morphPosition x + self radius) >= ownerExtent x) "Hit right wall"
		ifTrue: [ 
			hitWall := true.
			self morphPosition: (ownerExtent x - self radius) 
									@ (self morphPosition y). 
			myDelta := myDelta x negated @ myDelta y.
			otherDelta := myDelta x @ myDelta y negated.
	].
	((self morphPosition y + self radius) >= ownerExtent y) "Hit bottom wall"
		ifTrue: [ 
			hitWall := true.
			self morphPosition: (self morphPosition x) 
									@ (ownerExtent y - self  radius). 
			myDelta := myDelta x  @ myDelta y negated.
			otherDelta := myDelta x negated @ myDelta y.
	].

	hitWall ifTrue: [ 
		color := Color random.
		self rotateBy: 30 atRandom.
		bounceCount := 1 + bounceCount . "How many times I hit a wall"
		"clone self with different direction"	
		(self numLiveInstances < 10)	"Don't spawn exponentially"
		ifTrue: [ | myClone |
			myClone := self copy.
			myClone myDelta: otherDelta;
					color: Color random;
					openInWorld; 
					startStepping.
		]
	].


! !

!AnimatedStar methodsFor: 'updating' stamp: 'KenD 31/May/2025, 8:58:23 pm (UTC)'!
startStepping

	| myWorld |
	myWorld := self runningWorld.
	myWorld ifNotNil: [
		myWorld startStepping: self 
		   		 at: Time localMillisecondClock 
		  		 selector: #step 
		  		 stepTime: self stepTime.
	]! !

!AnimatedStar methodsFor: 'updating' stamp: 'KenD 31/May/2025, 8:47:54 pm (UTC)'!
step

	"If lifetime over, stop stepping and delete self, else animate a step"
	(bounceCount < self maxBounce) 
		ifTrue:  [ self animateAStep ]
	 	ifFalse: [ self terminate ]! !

!AnimatedStar methodsFor: 'updating' stamp: 'KenD 31/May/2025, 8:50:53 pm (UTC)'!
terminate

	isTerminating := true. "Visual 'bang'"
	self stopStepping; redrawNeeded.
	[(Delay forMilliseconds: 300) wait.
	  self delete] fork.! !

!AnimatedStar methodsFor: 'menus' stamp: 'KenD 31/May/2025, 8:28:59 pm (UTC)'!
addCustomMenuItems: aCustomMenu hand: aHandMorph
	"Add morph-specific items to the given menu which was invoked by the given hand.  This method provides is invoked both from the halo-menu and from the control-menu regimes."

	super addCustomMenuItems: aCustomMenu hand: aHandMorph.
	aCustomMenu 
		"addLine;"
		add: 'start stepping' action: #startStepping;
		add: 'stop stepping' action: #stopStepping! !
