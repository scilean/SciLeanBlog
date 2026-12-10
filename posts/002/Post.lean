import VersoBlog

open Verso Genre Blog

#doc (Post) "The sphere drag challenge" =>

%%%
authors := ["Tomáš Skřivan"]
date := {year := 2026, month := 11, day := 14}
categories := []
draft := true
%%%

_First draft. Sections marked TODO are still open._

Along with the announcement of NumLean and SciLean, I would like to propose a challenge, an open problem that can guide the development of these libraries.

The problem is easy to state: write a program that computes the drag force on a sphere moving through a liquid, with a formal guarantee on its error. The precise mathematical statement comes below.

The challenge has several purposes.

First, I believe that resolving it up to a Reynolds number of roughly 200 requires relatively standard techniques. In that range the flow around the sphere settles into a steady state, and the problem becomes a nice testing ground for a formally verified finite element library, which the challenge needs anyway.

Second, in the years of working on SciLean I have always struggled to explain to the software verification community why I'm working on this project. In the announcement post I'm trying to convey that proving the absolute correctness of numerical programs is often not helpful, not practical or not possible. I would like to be proven wrong, and a resolution of this challenge would make me update my priors. In the meantime, I hope the challenge helps the formal verification community see that formal methods can bring a lot to scientific computing even when they are not used to provide full formal correctness.

Lastly, it is a taunt to all the big AI companies. They are mining the big open problems of mathematics, leaving mathematicians in disarray and the public wondering what the point of resolving these problems was in the first place. I believe that resolving this challenge for high Reynolds numbers requires, to a certain degree, solving "the turbulence problem": predicting turbulent flows efficiently and accurately. Achieving that could have a huge engineering impact! So please, throw your compute and your millions of dollars at it. I have provided the basic infrastructure for talking about numerical methods in Lean; now it is your turn.

Before stating the problem precisely, a disclaimer: I'm not a professional mathematician, and the formulation below might contain bugs. A negative resolution, i.e. showing that the problem as stated is not well posed, is of little interest (we can solve Millennium problems for breakfast now). If the statement turns out to be broken, the right fix is probably a stricter assumption on the initial conditions, or an additional term in the Navier–Stokes equations that prevents unphysical behavior in extreme regimes, and I'm happy to amend it.

# The regimes

_TODO: check the thresholds against the literature and add references._

The difficulty of the problem depends heavily on the Reynolds number $`\mathrm{Re} = U D / \nu`, where $`U` is the speed of the sphere, $`D` its diameter and $`\nu` the kinematic viscosity of the fluid.

* $`\mathrm{Re} \ll 1`: Stokes flow, with the closed form $`C_D = 24/\mathrm{Re}` and Oseen's and later corrections.
* $`\mathrm{Re} \approx 20`–$`210`: steady axisymmetric flow with a separated recirculation bubble behind the sphere.
* $`\mathrm{Re} \approx 210`–$`270`: still steady, but no longer axisymmetric.
* $`\mathrm{Re} \gtrsim 270`: periodic vortex shedding, then increasingly irregular wakes.
* $`\mathrm{Re} \approx 3 \cdot 10^5`: the drag crisis, where the boundary layer turns turbulent and the drag drops sharply.

# Mathematical formulation

We work in the frame of the sphere, in units where the diameter of the sphere, its speed and the density of the fluid are all equal to one. The sphere is the ball $`B = \{ x \in \mathbb{R}^3 \mid |x| \le 1/2 \}`, the fluid fills the exterior domain $`\Omega = \mathbb{R}^3 \setminus B`, and far from the sphere the fluid moves with velocity $`e_1`. The only parameter left is the Reynolds number $`\mathrm{Re}`.

## The flow

The velocity $`u(t, x)` and the pressure $`p(t, x)` of the fluid solve the incompressible Navier–Stokes equations
$$`
\begin{aligned}
\partial_t u + (u \cdot \nabla) u + \nabla p &= \frac{1}{\mathrm{Re}} \Delta u, & \nabla \cdot u &= 0 & &\text{in } (0, \infty) \times \Omega, \\
u &= 0 & & & &\text{on } (0, \infty) \times \partial B, \\
u(t, x) &\to e_1, & p(t, x) &\to 0 & &\text{as } |x| \to \infty, \\
u(0, x) &= u_0(x) & & & &\text{in } \Omega.
\end{aligned}
`
The condition $`u = 0` on the sphere is the no-slip condition, and the pressure is normalized to vanish at infinity (it does not change the force).

The initial condition $`u_0` has to be compatible with the boundary conditions: divergence free, zero on the sphere and equal to $`e_1` at infinity. A simple example is obtained from the vector potential $`A(x) = \tfrac{1}{2} e_1 \times x` of the uniform flow, $`\nabla \times A = e_1`. Take a smooth radial cutoff $`\chi` with $`\chi(x) = 0` for $`|x| \le 3/4` and $`\chi(x) = 1` for $`|x| \ge 1`, and set
$$`\bar u_0 = \nabla \times (\chi A).`
This field is divergence free, vanishes near the sphere and equals $`e_1` for $`|x| \ge 1`. How to choose the initial condition in general is discussed below.

## The drag

The force of the fluid on the sphere at time $`t` is
$$`F(t) = \int_{\partial B} \sigma(t, x)\, n(x) \, dS(x), \qquad \sigma = -p I + \frac{1}{\mathrm{Re}} \left( \nabla u + \nabla u^T \right),`
where $`n(x) = x / |x|` is the outward normal of the sphere. The drag is its component in the direction of the flow, and we measure it with the drag coefficient
$$`C_D(t) = \frac{F(t) \cdot e_1}{\tfrac{1}{2} \cdot \tfrac{\pi}{4}} = \frac{8}{\pi} F(t) \cdot e_1.`

From a certain Reynolds number on, the flow never becomes steady, so instead of the drag at a fixed time we look at its long-term average
$$`\bar C_D = \lim_{T \to \infty} \frac{1}{T} \int_0^T C_D(t) \, dt.`
For low Reynolds numbers the flow converges to a steady state and $`\bar C_D` is simply its drag. To measure how unsteady the flow is, we are also interested in the variance
$$`\sigma_D^2 = \lim_{T \to \infty} \frac{1}{T} \int_0^T \left( C_D(t) - \bar C_D \right)^2 dt.`

Part of the problem is to determine whether these numbers are well defined.

## The initial conditions

There is one complication: how do we choose the initial condition? My conjecture is that, thanks to the viscosity, the initial condition does not really matter for $`\bar C_D` and $`\sigma_D^2`. To avoid unphysical solutions, we pose the problem as an average over a family of random initial conditions
$$`u_0 = \bar u_0 + \nabla \times \varphi,`
where $`\varphi` is a random smooth vector field supported in the shell $`\{ 3/4 \le |x| \le 2 \}`, distributed according to a probability measure $`\mu`. The perturbation $`\nabla \times \varphi` is again divergence free and vanishes near the sphere and at infinity, so every such $`u_0` satisfies the boundary conditions. The quantities of the challenge are then
$$`
\bar C_D(\mathrm{Re}) = \mathbb{E}_{\varphi \sim \mu} \left[ \bar C_D \right], \qquad
\sigma_D^2(\mathrm{Re}) = \mathbb{E}_{\varphi \sim \mu} \left[ \sigma_D^2 \right].
`

_TODO: choose $`\mu` concretely, for example $`\varphi = \varepsilon \sum_{k=1}^N \xi_k \varphi_k` with fixed smooth fields $`\varphi_k` and independent standard Gaussian $`\xi_k`. Should the expectation also count the spread of $`\bar C_D` between initial conditions when the flow has several attractors?_

The measure over the initial conditions is the weakest point of this formulation. Its role is to rule out mathematical "bugs" in the statement, such as unstable solutions or a potential finite-time blowup from adversarially constructed initial conditions. Neither is a physically relevant scenario.

## The program

A program cannot output a real number, so for a given Reynolds number we ask for a program that produces a floating-point number, together with a proof that it is close to the ideal value. In Lean, the statement could look like this:
```
/-- The time- and ensemble-averaged drag coefficient `C̄_D(Re)` defined above. -/
noncomputable def meanDrag (Re : ℝ) : ℝ := sorry

def dragCoefficient (Re : Float) : Float := sorry

theorem dragCoefficient_spec (Re : Float) (hRe : 0 < Re) :
    |toReal (dragCoefficient Re) - meanDrag (toReal Re)|
      ≤ 0.01 * |meanDrag (toReal Re)| + ulp (meanDrag (toReal Re)) := sorry
```
In words: for every positive Reynolds number, the program computes the averaged drag coefficient up to a relative error of one percent and the rounding of the result.

_TODO: the same requirement for the variance $`\sigma_D^2`, which can be zero, so probably relative to $`\bar C_D^2` rather than to itself._

The program also has to be efficient. If a well-tested simulation code runs overnight on a desktop computer with a similar observed error, but the submitted program needs a supercomputer for months, the solution is of very little practical interest and I would consider it rather unsatisfactory.

_TODO: state the runtime budget precisely, e.g. relative to a reference solver on reference hardware._

# Partial resolutions

The ultimate goal is a program that works for any Reynolds number. Partial resolutions are more than welcome too, for example:

* *A range of Reynolds numbers*, i.e. the theorem above with the hypothesis $`\mathrm{Re} \in [a, b]`. Up to $`\mathrm{Re} \approx 200`, where the flow is steady and axisymmetric, I believe this is within reach of standard techniques.
* *Real semantics only*: a program generic in the scalar type, `{R Rs : Type} [RealModelOps R Rs]`, with the bound proved for `R = ℝ` and the program run with `R = Float`. This is the approach of the example in the announcement post, and it leaves the floating-point rounding out of the proof.

```
def dragCoefficient {R Rs : Type} [RealModelOps R Rs] (Re : R) : R := sorry

theorem dragCoefficient_spec (Re : ℝ) (hRe : Re ∈ Set.Icc 1 200) :
    |dragCoefficient (R := ℝ) Re - meanDrag Re| ≤ 0.01 * |meanDrag Re| := sorry
```

_TODO: which standard results may be assumed as hypotheses (existence and regularity of solutions, existence of the limits) and still count as a partial resolution._

# Reference data

_TODO: experimental curves and high-accuracy numerical results to compare against._

# Where SciLean stands

_TODO: which pieces exist (NumLean, SciLeanFEM, SciLeanAMR, …) and which are missing._

# How to take part

_TODO: where to submit, discussion, leaderboard._
