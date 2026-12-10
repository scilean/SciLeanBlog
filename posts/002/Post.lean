import VersoBlog

open Verso Genre Blog

#doc (Post) "SciLean by example: the ground state of a crystal" =>

%%%
authors := ["Tomáš Skřivan"]
date := {year := 2026, month := 11, day := 14}
categories := []
draft := true
%%%

In the [announcement of NumLean and SciLean](blog/2026-11-14-scilean-scientific-computing-in-lean/) I argued that with AI and Lean we can focus on formulating scientific problems mathematically and on stating in what approximate sense we want them solved, and let the computer produce the code, with a formal guarantee that it computes what we asked for. In this post I show what such a workflow looks like on a small example.

_TODO: links point to SciLean `master`; check them once the Schrödinger example is merged and the repository is public. Once SciLeanDocs is on `v4.35.0`, the code blocks can become checked `lean'` blocks._

Let's study the behavior of an electron in a crystal. For the sake of exposition, we will consider only a very simplified, one-dimensional version of the problem.

The dynamics of the electron is described by the Schrödinger equation, in which the crystal structure enters through an $`L`-periodic potential $`V`. In units where $`\hbar = m = 1`, it reads
$$`
\begin{aligned}
i \frac{\partial \psi}{\partial t} &= -\frac{1}{2} \frac{\partial^2 \psi}{\partial x^2} + V(x)\, \psi \\
\psi(t, x + L) &= \psi(t, x)
\end{aligned}
`

The question we will try to answer is: what is the ground state energy of this system, and how does it change when we perturb the potential?

The ground state energy is the smallest energy among all possible states:

$$`
\begin{aligned}
E_0 = \inf \Bigg\{ & \int_0^L \tfrac{1}{2} |\psi'(x)|^2 + V(x)\, |\psi(x)|^2 \, dx \;\Bigg|\; \\
& \psi \in C^2(\mathbb{R}, \mathbb{C}),\ \psi(x + L) = \psi(x),\ \int_0^L |\psi(x)|^2 \, dx = 1 \Bigg\}.
\end{aligned}
`

In Lean, we define $`E_0` as the function `groundEnergy`:

```
noncomputable
def energy (V : ℝ → ℝ) (L : ℝ) (ψ : ℝ → ℂ) : ℝ :=
  ∫ x in (0 : ℝ)..L, ‖deriv ψ x‖ ^ 2 / 2 + V x * ‖ψ x‖ ^ 2

structure IsState (L : ℝ) (ψ : ℝ → ℂ) : Prop where
  contDiff : ContDiff ℝ 2 ψ
  periodic : Function.Periodic ψ L
  normalized : ∫ x in (0 : ℝ)..L, ‖ψ x‖ ^ 2 = 1

noncomputable
def groundEnergy (V : ℝ → ℝ) (L : ℝ) : ℝ :=
  ⨅ ψ : {ψ : ℝ → ℂ // IsState L ψ}, energy V L ψ
```
Here `⨅` is Mathlib's notation for the infimum, which is taken over all admissible states.

Our goal now is to obtain a computable function that approximates `groundEnergy` in some well-defined sense. We will call this function `groundState`, because in addition to the energy it also computes an approximation of the ground state itself. Using NumLean's abstractions such as `RealModelOps`, which says that `R` has the operations of the real numbers and that `Rs` behaves like an array of values of type `R`, we can write down the declaration of `groundState` as:
```
variable {R : Type} {Rs : Type} [RealModelOps R Rs]

variable (R) in
structure GroundState (n : ℕ) where
  -- the discrete energy of `state`
  energy : R
  -- the wavefunction at the nodes `xᵢ = i L / n`, positive and normalized
  state : R^[n]

def groundState (V : R → R) (L : R) (n : ℕ) (iterations : ℕ := 100) :
    GroundState R n := sorry
```

The body of `groundState` is a placeholder `sorry`, which will be filled in by the AI. The declaration already anticipates the approximations we will make in the implementation: we have to discretize space into `n` nodes, and we will compute the eigenvalue and the eigenstate with the power method, running `iterations` steps. Before writing down in what approximate sense `groundState` computes `groundEnergy`, let's have a closer look at the main idea behind NumLean, the typeclass `RealModelOps`.

The typeclass `RealModelOps R Rs` allows us to write functions that are generic in the scalar type `R` and its storage type `Rs`. We can then instantiate a program with `R = ℝ` to prove its mathematical properties, or with `R = Float` to actually run it.

Proving the mathematical properties for `R = ℝ` gives us the first level of assurance: if we interpret all floating-point operations of the program as real number operations, the program computes what we want. To further increase the trust in the generated program, we can connect its `R = ℝ` and `R = Float` instantiations using the instances `LawfulRoundingROps Float` and `LawfulRoundingTensorRingOps (Buffer Float) Float`, which relate the floating-point operations to the real number operations with appropriate bounds on the rounding error. For simplicity, we will focus only on proving correctness for `R = ℝ` in this example.

# Approximation specification

What should the specification of `groundState` look like? The natural specification is that, for a given allowed error, we know which values of `n` and `iterations` to pick:

```
def nOfError (ε : Float) : ℕ := sorry
def iterOfError (ε : Float) : ℕ := sorry

theorem groundState_approx (ε : Float) (V : Float → Float) (L : Float)
    (n iter : ℕ) (hε : ε > 0) (hL : L > 0)
    (hn : n ≥ nOfError ε) (hiter : iter ≥ iterOfError ε) :
    |toReal (groundState V L n iter).energy -
      groundEnergy (fun x => toReal (V (toFloat x))) (toReal L)|
      ≤ toReal ε := sorry
```

In words, we want two functions `nOfError` and `iterOfError` that, for a given error `ε`, tell us how to pick the number of nodes `n` and the number of power method iterations `iter` so that the computed ground state energy is off by at most `ε`.

As stated, this theorem is most likely either false or not very useful. The functions `nOfError` and `iterOfError` likely depend on the potential `V`. Of course, there are only finitely many functions `V : Float → Float`, so we could take the maximum of `nOfError` and `iterOfError` over all of them, but the resulting numbers would be so galactic that they would be absolutely impractical. Similarly, the potential `V` originates from some real-valued potential `V' : ℝ → ℝ`, on which we should likely impose some sensible conditions such as sufficient smoothness and periodicity. Another issue is: what if we choose `ε` close to the smallest positive floating-point number? This might force the implementation to employ some higher-precision arithmetic, which would tank the performance and overcomplicate the implementation.

Even after ironing out all these issues, I think that providing an implementation satisfying such a specification, and proving that it does, would be unnecessarily difficult for most practical applications. A much better approach is to ask the AI to provide an implementation of `groundState` together with a proven theorem stating that it computes `groundEnergy` in some sensible approximate sense. Here is what the AI came up with:

```
theorem groundState_energy_isBigO (V : ℝ → ℝ) (L : ℝ) (n k : ℕ → ℕ)
    (hL : 0 < L) (hV : ContDiff ℝ 2 V) (hVL : Function.Periodic V L)
    (hgs : ∃ ψ, IsGroundState V L ψ) (hn : Tendsto n atTop atTop) :
    ∃ q ∈ Set.Ico (0 : ℝ) 1,
      (fun j => (groundState V L (n j) (k j)).energy - groundEnergy V L)
        =O[atTop] fun j => (L / n j) ^ 2 + q ^ k j :=
  Spec.Examples.Schrodinger.groundState_energy_isBigO V L n k hV hL hVL hgs hn
```
In words: for a positive period (`hL`) and a twice continuously differentiable (`hV`), periodic (`hVL`) potential `V`, assuming that a ground state exists (`hgs`) and that the number of nodes $`n_j` goes to infinity as $`j \to \infty` (`hn`), there exists $`q \in [0, 1)` such that the error $`\varepsilon_j` of the computed energy behaves as
$$`\varepsilon_j = \mathcal{O}\left( \left(\frac{L}{n_j}\right)^2 + q^{k_j} \right) \qquad \text{as } j \to \infty.`

Let's dissect this statement. First of all, it is exactly the case where we prove properties of the program with all floating-point operations interpreted as real number operations, i.e. the `R = ℝ` case. Furthermore, it only gives us the asymptotic behavior of the program as we increase `n` and `k` (the iteration count).

The assumptions `hL`, `hV`, `hVL` and `hn` are expected and natural. The assumption `hgs` about the existence of the ground state, however, is quite curious. Why do we need it? Well, we don't, but proving it is rather non-trivial and Mathlib is not yet well equipped to do it. It is also a standard textbook result that we can safely assume, and proving it just for this particular case would be a waste of resources.

It is important to realize, however, that such assumptions will naturally arise in many real-world problems, and that it will be very hard or impractical to remove them. Consider a problem in fluid dynamics: the analogous assumption would be the existence and smoothness of solutions to the Navier–Stokes equations. Now we know that there are initial conditions that cause a blowup, but that does not mean that the solution does not exist for initial conditions of practical interest. Yet requiring a proof that the solution indeed exists could dwarf the effort of providing practically useful simulation code.

Similarly, we can ask the AI how the ground state energy changes when we perturb the potential. For a potential `V lam` that depends on a parameter `lam`, the derivative of the ground state energy with respect to `lam` can be computed as the expectation of the perturbation `dV` under the computed ground state. This time the generated theorem states correctness only as a limit, without the rate of convergence we had before:
```
theorem groundState_expect_tendsto (V dV : ℝ → ℝ → ℝ) (L lam : ℝ)
    (n k : ℕ → ℕ) (hV : ContDiff ℝ 2 ↿V) (hL : 0 < L)
    (hVL : ∀ lam, Function.Periodic (V lam) L)
    (hdV : ∀ lam x, HasDerivAt (fun lam => V lam x) (dV lam x) lam)
    (hgs : ∃ ψ, IsGroundState (V lam) L ψ)
    (hE : DifferentiableAt ℝ (fun lam => groundEnergy (V lam) L) lam)
    (hn : Tendsto n atTop atTop) (hk : Tendsto k atTop atTop) :
    Tendsto (fun j => (groundState (V lam) L (n j) (k j)).expect (dV lam) L)
      atTop (𝓝 (deriv (fun lam => groundEnergy (V lam) L) lam)) :=
  Spec.Examples.Schrodinger.groundState_expect_tendsto
    V dV L lam n k hV hL hVL hdV hgs hE hn hk
```
Apart from the previous assumptions, we also need to assume that the parametrized potential is differentiable in the parameter, with derivative `dV` (`hdV`). The most interesting new assumption is that the ground state energy is differentiable (`hE`). This assumption can probably be replaced by the assumption that the ground state is unique, i.e. that the eigenspace corresponding to the ground state energy is one-dimensional.

# Trying it out

Let's run the program on a potential for which we know the answer. For the cosine potential $`V(x) = \lambda \cos(2 \pi x)` on a ring of length $`L = 1`, the Schrödinger equation becomes the Mathieu equation, and the ground state energy is
$$`E_0(\lambda) = \frac{\pi^2}{2}\, a_0\!\left(\frac{\lambda}{\pi^2}\right),`
where $`a_0` is the Mathieu characteristic value, available in any library of special functions. For small $`\lambda`, second-order perturbation theory gives the closed forms
$$`E_0(\lambda) \approx -\frac{\lambda^2}{4 \pi^2}, \qquad \frac{d E_0}{d \lambda} \approx -\frac{\lambda}{2 \pi^2}.`
At $`\lambda = 1` the exact values are $`E_0 = -0.0253019\ldots` and $`dE_0/d\lambda = -0.0505472\ldots`, and the perturbative formulas give $`-0.02533` and $`-0.05066`.

In Lean, the potential and its derivative with respect to $`\lambda` are
```
def V (lam x : Float) : Float := lam * Float.cos (2 * 3.141592653589793 * x)
def dV (_lam x : Float) : Float := Float.cos (2 * 3.141592653589793 * x)

#eval (groundState (V 1) 1 64).energy            -- -0.025322
#eval (groundState (V 1) 1 64).expect (dV 1) 1   -- -0.050588
```
and refining the grid gives (errors in absolute value, 100 iterations each):
```
     n     energy      error    derivative     error
    16   -0.025629   3.3e-4     -0.051200     6.5e-4
    32   -0.025383   8.1e-5     -0.050709     1.6e-4
    64   -0.025322   2.0e-5     -0.050588     4.0e-5
   128   -0.025307   5.1e-6     -0.050557     1.0e-5
   256   -0.025303   1.3e-6     -0.050550     2.5e-6
  1000   -0.025302   8.3e-8     -0.050547     1.7e-7
 exact   -0.0253019             -0.0505472
```
Every doubling of `n` divides the error by four, which is exactly the $`(L/n)^2` term of the theorem, and after 100 iterations the $`q^k` term is no longer visible. The derivative converges at the same rate, even though its theorem only promises convergence, without a rate.

Notice what the theorems do not tell us: they say how the error behaves, not how large it is. The constant hidden in $`\mathcal{O}` is unknown, so to learn that 64 nodes give four correct digits we still had to compare against the exact value. The proofs guarantee that we compute the right quantity and that refining the grid converges to it; the size of the error at a given grid still comes from experiment.

# Wrapping up

Let me summarize the workflow. We start by writing down the ideal specification of the program. Then we let the AI generate the implementation and state in what approximate sense it computes the specification. After that, we enter an AI–human loop in which we refine the approximate specification to our satisfaction, and finally we run the program and check it against what we know.

What did we gain? A short and fast program, a single tridiagonal solve per iteration, together with proofs that it computes the ground state energy and its derivative, rather than something that merely agrees with a test. What we did not get is a guaranteed number of correct digits. Explicit, practically useful error bounds are much harder to obtain, and asking for them on a really hard problem is the point of the [sphere drag challenge](blog/2026-11-14-the-sphere-drag-challenge/).

If you would like to try this yourself, the example lives in SciLean: the program in `SciLeanExamples/Schrodinger.lean` and the theorems in `SciLeanExamples/SchrodingerSpec.lean`. Change the potential, or ask your AI for a different method together with a theorem about it, and see how far you get.
