# Test Priority: animation

The hand-maintained tiers of the bridged classes, the input of `tool/testplan_report.dart`. Every row names a class the bridges register (the guard `test/testplan_fresh_test.dart` checks it); a bridged class no priority file names is Hardly Relevant. The counts and coverage are measured in the generated `testplan_*.md` files.

## Essential

Core classes used in virtually every Flutter application.

| Class | Description |
| --- | --- |
| AnimationController | Animation control - fundamental |
| Animation | Base animation class |
| Curve | Easing curves |
| CurvedAnimation | Animation with curve |
| Tween | Value interpolation |
| Curves | A collection of common animation curves |

## Important

Commonly used classes for intermediate Flutter development.

| Class | Description |
| --- | --- |
| AnimationStyle | Animation styling |
| AlwaysStoppedAnimation | Static animation value |
| Animatable | Base animatable |
| CompoundAnimation | Combined animations |
| ProxyAnimation | Animation proxy |
| ReverseAnimation | Reversed animation |
| TrainHoppingAnimation | Animation switching |
| TweenSequence | Sequenced tweens |
| TweenSequenceItem | Sequence item |
| FlippedTweenSequence | Reversed sequence |
| AnimationStatus | The status of an animation |
| ColorTween | An interpolation between two colors |
| CurveTween | Transforms the value of the given animation by the given curve |
| IntTween | An interpolation between two integers that rounds |
| Interval | A curve that is 0.0 until begin, then curved (according to curve) from 0.0 at begin to... |
| RectTween | An interpolation between two rectangles |
| SizeTween | An interpolation between two sizes |

## Secondary

Specialized classes for advanced use cases.

| Class | Description |
| --- | --- |
| AnimationMax | Max of animations |
| AnimationMin | Min of animations |
| AnimationMean | Average of animations |
| AnimationWithParentMixin | Parent animation mixin |
| AnimationBehavior | Configures how an AnimationController behaves when animations are disabled |
| CatmullRomCurve | An animation easing curve that passes smoothly through the given control points using... |
| CatmullRomSpline | A 2D spline that passes smoothly through the given control points using a centripetal... |
| ConstantTween | A tween with a constant value |
| Cubic | A cubic polynomial mapping of the unit interval |
| ElasticInCurve | An oscillating curve that grows in magnitude while overshooting its bounds |
| ElasticInOutCurve | An oscillating curve that grows and then shrinks in magnitude while overshooting its... |
| ElasticOutCurve | An oscillating curve that shrinks in magnitude while overshooting its bounds |
| FlippedCurve | A curve that is the reversed inversion of its given curve |
| ReverseTween | A Tween that evaluates its parent in reverse |
| SawTooth | A sawtooth curve that repeats a given number of times over the unit interval |
| Split | A curve that progresses according to beginCurve until split, then according to endCurve |
| StepTween | An interpolation between two integers that floors |
| ThreePointCubic | A cubic polynomial composed of two curves that share a common center point |
| Threshold | A curve that is 0.0 until it hits the threshold, then it jumps to 1.0 |

## Hardly Relevant

Internal/low-level classes rarely used directly.

| Class | Description |
| --- | --- |
| AnimationEagerListenerMixin | Eager listener mixin |
| AnimationLazyListenerMixin | Lazy listener mixin |
| AnimationLocalListenersMixin | Local listeners mixin |
| AnimationLocalStatusListenersMixin | Status listeners mixin |
| Curve2D | Abstract class that defines an API for evaluating 2D parametric curves |
| Curve2DSample | A class that holds a sample of a 2D parametric curve, containing the value (the X, Y... |
| ParametricCurve | An abstract class providing an interface for evaluating a parametric curve |
