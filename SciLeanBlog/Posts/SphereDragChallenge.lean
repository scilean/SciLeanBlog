import VersoBlog

open Verso Genre Blog

#doc (Post) "The sphere drag challenge" =>

%%%
authors := ["Tomáš Skřivan"]
date := {year := 2026, month := 11, day := 14}
categories := []
draft := true
%%%

_Sketch. Sections marked TODO are still open._

A lot of progress in mathematics is fueled by open problems, and progress in machine learning by benchmarks. I think a similar goalpost will help verified scientific computing. Solving the challenge is not the real objective; the objective is the tools we build along the way, which can then be used in science and engineering.

# The problem

Write a program that computes the drag on a sphere moving at constant velocity through an incompressible viscous fluid, for an arbitrary Reynolds number $`\mathrm{Re} = U D / \nu`.

The output is the drag coefficient $`C_D(\mathrm{Re}) = F_D / (\tfrac{1}{2} \rho U^2 \pi D^2 / 4)`, time-averaged where the flow is unsteady.

This seemingly innocuous problem is beyond the reach of our understanding. Understanding turbulence, whatever that means, should resolve it. The converse is not true, but the challenge is a good stepping stone.

# Why it is hard: the regimes

_TODO: check the thresholds against the literature and add references._

* $`\mathrm{Re} \ll 1`: Stokes flow, $`C_D = 24/\mathrm{Re}`, with Oseen's and later corrections. Closed form.
* $`\mathrm{Re} \approx 20`–$`210`: steady axisymmetric flow with a separated recirculation bubble behind the sphere.
* $`\mathrm{Re} \approx 210`–$`270`: steady, but no longer axisymmetric.
* $`\mathrm{Re} \approx 270` and above: periodic vortex shedding, then increasingly irregular wakes.
* $`\mathrm{Re} \approx 3 \cdot 10^5`: the drag crisis, where the boundary layer turns turbulent and $`C_D` drops sharply.

# Tiers

* *Tier 1, $`\mathrm{Re} \lesssim 200`*: steady axisymmetric flow. Reachable with standard techniques (finite elements, Navier–Stokes solver, mesh refinement), and a good motivating goal for SciLean. A year or two at the current rate, maybe months.
* *Tier 2, unsteady laminar wake*: time averaging, 3D, much larger computations.
* *Tier 3, beyond*: requires new mathematical understanding of turbulence and new computational methods.

# What counts as a solution

_TODO: the core open question of the challenge._

* What is specified formally: the Navier–Stokes problem, the drag functional, the meaning of "the drag" when the flow is unsteady or the solution is not unique.
* What is guaranteed: a verified discretization with an a posteriori error bound? Convergence under stated assumptions? Agreement with reference data within a tolerance?
* Which parts may stay unverified (solver tolerances, floating point) and how that is stated.
* How a submission is checked, and its runtime budget.

# Reference data

_TODO: experimental curves and high-accuracy numerical results to compare against._

# Where SciLean stands

_TODO: which pieces exist (NumLean, SciLeanFEM, SciLeanAMR, …) and which are missing._

# How to take part

_TODO: where to submit, discussion, leaderboard._
