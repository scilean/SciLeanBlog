import VersoBlog

open Verso Genre Blog

#doc (Post) "The Sphere Drag Challenge" =>

%%%
authors := ["Tomáš Skřivan"]
date := {year := 2026, month := 12, day := 15}
categories := []
draft := true
%%%

Along with the announcement of NumLean and SciLean, I would like to propose a challenge, an open problem that can guide the development of these libraries.

The problem is easy to state: write a program that computes the drag force on a sphere moving through a liquid, with a formal guarantee on its error. The precise statement is formalized in Lean in the repository [SphereDragChallenge](https://github.com/scilean/SphereDragChallenge), and this post explains it.

The challenge has several purposes.

First, I believe that resolving it up to a Reynolds number of roughly 200 requires relatively standard techniques. In that range the flow around the sphere settles into a steady state, and the problem becomes a nice testing ground for a formally verified finite element library which I would like to develop.

Second, in the years of working on SciLean I have always struggled to explain to the software verification community why I'm working on this project. In the announcement post I'm trying to convey that proving the absolute correctness of numerical programs is often not helpful, not practical or not possible. I would like to be proven wrong, and a resolution of this challenge would help me to change my mind about this. In the meantime, I hope the challenge helps the formal verification community see the shear complexity of providing precise and formally verified error bounds but also see that formal methods can provide many other benefits even when such error bounds are not proven.

Lastly, it is a taunt to all the big AI companies. They are mining the big open problems of mathematics, leaving mathematicians in disarray and the public wondering what was the point of resolving these problems in the first place. I believe that resolving this challenge for high Reynolds numbers requires, to a certain degree, solving "the turbulence problem": predicting turbulent flows efficiently and accurately. Achieving that could have a huge engineering impact! So please, throw your compute and your millions of dollars at it. I have provided the basic infrastructure for talking about numerical methods in Lean; now it is your turn.

Before stating the problem precisely, a disclaimer: I'm not a professional mathematician, and the formulation below might contain bugs. A negative resolution, i.e. showing that the problem as stated is not well posed, is of little interest. If the statement turns out to be broken, the right fix is probably a stricter assumption on the initial conditions, or an additional term in the Navier–Stokes equations that prevents unphysical behavior in extreme regimes, and I'm happy to amend it.

# The regimes

The difficulty of the problem depends heavily on the Reynolds number $`\mathrm{Re} = 2 a U / \nu`, where $`a` is the radius of the sphere, $`U` its speed and $`\nu` the kinematic viscosity of the fluid. The flow behind a sphere goes through a well-studied sequence of regimes:

* $`\mathrm{Re} \ll 1`: creeping (Stokes) flow, with the closed form $`C_D = 24/\mathrm{Re}` and Oseen's correction $`C_D \approx \frac{24}{\mathrm{Re}} \left( 1 + \frac{3}{16} \mathrm{Re} \right)`.
* $`\mathrm{Re} \approx 20`–$`210`: steady axisymmetric flow, with a recirculation bubble behind the sphere that grows with $`\mathrm{Re}`.
* $`\mathrm{Re} \approx 210`–$`270`: still steady, but the axial symmetry is broken and the wake is oblique, so the sphere also feels a lift force.
* $`\mathrm{Re} \approx 270`–$`350`: periodic vortex shedding.
* $`\mathrm{Re} \gtrsim 350`: the shedding becomes irregular and the wake gradually turns chaotic, then turbulent.
* $`\mathrm{Re} \approx 3 \cdot 10^5`: the drag crisis, where the boundary layer turns turbulent and the drag drops sharply.

# Mathematical formulation

We work in the frame of the sphere, in units where the radius of the sphere, its speed and the density of the fluid are all equal to one. The sphere is the unit ball $`B_1`, the fluid fills the exterior domain $`\Omega = \mathbb{R}^3 \setminus \bar B_1`, and far from the sphere the fluid moves with velocity $`e_1 = (1, 0, 0)`. The only parameter left is the Reynolds number, which enters through the viscosity $`\nu = 2 / \mathrm{Re}`.

## The flow

The velocity $`v(x, t)` and the pressure $`p(x, t)` of the fluid solve the incompressible Navier–Stokes equations
$$`
\begin{aligned}
\partial_t v + (v \cdot \nabla) v + \nabla p &= \nu \Delta v, & \nabla \cdot v &= 0 & &\text{in } \Omega \times (0, \infty), \\
v &= 0 & & & &\text{on } \partial B_1 \times (0, \infty), \\
v(x, t) &\to e_1, & p(x, t) &\to 0 & &\text{as } |x| \to \infty, \\
v(\cdot, t) &\to u_0 & & & &\text{in } L^2(\Omega) \text{ as } t \to 0^+.
\end{aligned}
`
The condition $`v = 0` on the sphere is the no-slip condition, and the pressure is normalized to vanish at infinity.

We ask for classical solutions: smooth up to the sphere for positive times, with a finite-energy perturbation of the free stream, $`v - e_1 \in L^2(\Omega)`, whose energy stays bounded on bounded time intervals. Smoothness only for $`t > 0` is deliberate. Smoothness up to $`t = 0` would require compatibility conditions between the initial velocity and the no-slip condition, which involve the non-local initial pressure, and generic smooth initial data fails them. The initial velocity $`u_0` is attained in $`L^2` instead.

The initial value problem is *well posed* if such a solution exists and is unique. Global existence of smooth solutions is open for general three-dimensional data, so well-posedness is not an assumption of the challenge but a part of it. It is only needed near the unperturbed flow, as explained below.

## The initial velocity

The initial velocity has to be compatible with the boundary conditions: divergence free, zero on the sphere and equal to $`e_1` at infinity. The basic example is obtained from the vector potential $`A(x) = \tfrac{1}{2} e_1 \times x` of the uniform flow, $`\nabla \times A = e_1`. Take a smooth cutoff $`f` with $`f(r) = 0` for $`r \le 1` and $`f(r) = 1` for $`r \ge 2`, and set
$$`\bar u_0 = \nabla \times \big( f(|x|) A(x) \big).`
This field is divergence free, vanishes on the sphere and equals $`e_1` for $`|x| \ge 2`: it is the free stream with the fluid near the sphere at rest.

The base flow $`\bar u_0` is axisymmetric, and so is everything computed from it: a solution that starts axisymmetric stays axisymmetric forever. Above $`\mathrm{Re} \approx 210`, however, the axisymmetric flow is unstable, and nature never realizes it. To rule out such unphysical solutions, we add a small random perturbation
$$`u_0 = \bar u_0 + \frac{\varepsilon}{N} \nabla \times (\chi \Psi_\xi), \qquad
\Psi_\xi(x) = \sum_{k \in \mathbb{Z}^3} \sum_{m = 1}^{3} e^{-|k|} \big( \xi_{k,m}^{\cos} \cos(k \cdot x) + \xi_{k,m}^{\sin} \sin(k \cdot x) \big) e_m,`
where the coefficients $`\xi` are independent and uniformly distributed on $`[-1, 1]`, $`\chi` is a smooth cutoff vanishing for $`|x| \le 1` and $`|x| \ge 4`, and $`N = \sum_{k, m} e^{-|k|} (1 + |k|)` normalizes the perturbation so that it is of size $`\varepsilon` for every sample. Taking the curl keeps the perturbation divergence free, and the cutoff keeps the no-slip condition and finite energy.

The repository proves that this setup does what it should: every sample is admissible initial data, and for every $`\varepsilon \neq 0` almost every sample breaks the axial symmetry.

My conjecture is that, thanks to the viscosity, the initial velocity does not really matter for the long-term statistics of the force. The perturbation only serves to break the symmetry, so all statistics are taken in the limit $`\varepsilon \to 0^+`.

The measure over the initial conditions is the weakest point of this formulation. Its role is to rule out mathematical "bugs" in the statement, such as unstable solutions or a potential finite-time blowup from adversarially constructed initial conditions. Neither is a physically relevant scenario.

## The force

The force of the fluid on the sphere at time $`t` is
$$`F(t) = \int_{\partial B_1} \sigma n \, dS, \qquad \sigma = -p I + \nu \left( \nabla v + \nabla v^T \right),`
where $`n(x) = x` is the normal of the sphere pointing into the fluid. We measure it with the force coefficients
$$`C(t) = \frac{F(t)}{\tfrac{1}{2} \rho U^2 \pi a^2} = \frac{2}{\pi} F(t).`
Its first component $`C_D = C_1` is the drag coefficient, and the other two are the lift and side force coefficients.

## The statistics

From a certain Reynolds number on, the flow never becomes steady, so instead of the force at a fixed time we look at its long-term statistics. Denote by $`\langle \cdot \rangle_T` the time average over the window $`[1, 1 + T]`, which starts away from the start-up of the flow at $`t = 0`, and by $`\mathbb{E}` the average over the random initial velocity. The *mean force coefficients* are
$$`\bar C_i = \lim_{\varepsilon \to 0^+} \lim_{T \to \infty} \mathbb{E} \left[ \langle C_i \rangle_T \right],`
and the mean drag coefficient $`\bar C_D = \bar C_1` is the main quantity of the challenge. To measure how unsteady the flow is, we are also interested in the covariances of the force fluctuations
$$`\Sigma_{ij} = \lim_{\varepsilon \to 0^+} \lim_{T \to \infty} \mathbb{E} \left[ \langle C_i C_j \rangle_T - \langle C_i \rangle_T \langle C_j \rangle_T \right].`
These are the fluctuations in time within one run, averaged over the runs: $`\sqrt{\Sigma_{11}}` is the root mean square of the drag fluctuation. It is zero in the steady regimes, and it does not mix in the spread between runs that settle into different states (at $`\mathrm{Re} = 250` the oblique wake can point in any direction).

Part of the problem is to show that these limits exist. If the long-term average turns out to be the same for almost every initial velocity, the conjecture above, then the ensemble average reduces to a single run; the repository proves this reduction.

## The program

The program takes a Reynolds number and returns all the statistics at once:
```
structure ForceStatistics where
  mean : Fin 3 → Float
  covariance : Fin 3 → Fin 3 → Float
```
A program cannot return the exact real numbers, so we ask for one percent accuracy. The proposition `stats.IsApproxSolution δ η Re` says that all the limits above exist and that every number $`\hat s` in `stats` is close to the corresponding statistic $`s`:
$$`|s - \hat s| < \delta \cdot |\hat s| + \eta,`
with $`\eta^2` instead of $`\eta` for the covariances, which are quadratic in the coefficients. The challenge uses $`\delta = 0.01` and $`\eta = 10^{-4}`. The absolute term is needed because some statistics are exactly zero, such as the covariances of a steady flow. The precise definition, including overflow, is in the repository.

A solver has to achieve this for every Reynolds number in a given set:
```
def IsCertifiedSolverOn (S : Set Float)
    (solver : (Re : Float) → ForceStatistics) : Prop :=
  ∀ Re ∈ S, IsWellPosedForSmallPerturbations Re.toReal ∧
    (solver Re).IsApproxSolution (δ := 0.01) (η := 1e-4) Re.toReal

def IsCertifiedSolver (solver : (Re : Float) → ForceStatistics) : Prop :=
  IsCertifiedSolverOn {Re | 0 < Re.toReal} solver
```
*The challenge* is to write `solver` and prove `IsCertifiedSolverOn S solver` for an interval `S` of Reynolds numbers, the larger the better. *The full challenge* is `IsCertifiedSolver solver`, i.e. to cover every finite positive Reynolds number.

Two more requirements cannot be expressed in Lean's logic:

* *It is a real program.* `solver` must be executable: no `noncomputable`, no `Classical.choice` and no table of precomputed answers.
* *It is efficient.* If a well-tested simulation code gets a similar observed error overnight on a desktop computer, a solver that needs a supercomputer for months is of little practical interest.

Partial resolutions, which solves `IsCertifiedSolverOn` for some set of Reynoldes numbers, are more than welcome too.


# How to take part

The formal statement lives in the [SphereDragChallenge](https://github.com/scilean/SphereDragChallenge) repository. If you find a bug in the statement, open an issue there: fixing the statement is the most valuable contribution right now. To announce a solution, partial or complete, open an issue with a link to the code and the proof; resolutions are listed in the repository's README. For discussion, use the comments below or the Lean Zulip.


# Looking forward

I would like to end on slightly philosoplical note. As AI is getting more and more powerful, I'm sure I share certain level of grief and loss of purpose with many artists, programmes and now mathematicias. Right now, there is lots of talk about understanding and exposition in mathematics. I have a slight reservation on how this is doing to scale if everyone is going to focus focus on writing expositions, who and why are going to read all of it? I personally think that the way forward is to tackle bigger and bolder problems.

I'm not a professional mathematician, I studied applied mathematics and now I write physic simulation software for visual effects. I can appreciate beautifully written code or a briliant argument in a mathematical proof. But I have always seen programming and math as a tool to build cool stuff. There is a saying "when theory meets practice" that always rubbed me the wrong. It is often brought up in cases where the theory is clearly incomplete and just serves practicioners to ignore the theory altogeter.

Looking at how research in applied fields progresses, there is often one seminal paper which formulates the impotant question and proposes a theory with a solution which solves 80% of the cases. Then there are decades of follow up research which keep on closing those remaing edge cases. With the increasing power of AI, where the cost of software and proof is approaching zero, I believe that we are now at the position where we should revisit the theory of many applied fields. Let's formulate the most important questions in their full complexity with all the messy details we observe in applications and let AI find the answers.

This challenge is my idea of going "bigger and bolder", let's see how long it will remain unresolved. A week? A month? A year? No one knows at this point ...
