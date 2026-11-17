import VersoBlog

open Verso Genre Blog

#doc (Post) "SciLean: scientific computing in Lean" =>

%%%
authors := ["Tomáš Skřivan"]
date := {year := 2026, month := 11, day := 14}
categories := []
draft := true
%%%

SciLean: scientific computing in Lean

Today I would like to announce NumLean and SciLean libraries for scientific computing in Lean. Which should allow people to write scientific computing programs and prove their properties.

I want this library to be useful to scientists such that they can focus doing the science, coming up with the mathematical models describing the real world, choosing appropriate physically inspired approximations etc. When doing new scienece often there isn't readily available solver for your particular scenario and you have to implement your own. Which is however costly and time consuming. As a consequence we do not explore all the possible models either because they do seem to us promising enough or too complicated to implement.

We are entering an era where large portion of code is AI generated. This might seemingly solve the problem but how can we make sure that the generated code is really doing what we want. This is where the promise of formal verification steps in and NumLean and SciLean is aiming to fill the gap. What is important to realize is that scientific computing is rather different from traditional software and I believe it also requires us to rethink how we apply formal verification to it.
The curious thing about scientific computing is that the specification often quite simple, solve a differential equation or computer a particular integral but the programs computing the answer can do it only approximately. Often the matter is even worse and we don't even know if the differential equation has a solution or the integral exists, yet in practice we apply the computational methods anyway as they often correctly predict what we observe in the experiment.

Reading the last sentence you might be wondering what use formal method can be after all. I think we need to rethink the role of formal methods here a bit. The advances in AI effectively driven the cost of formal verification to zero. Traditionally formally veryfing software was very expensive and time consuming and this only applied to critical pieces of software where bugs have high consequences. Scientific computing software is very different, it is often a throw away code that we use to model particular experiment or analyze some data.  The biggest problem is how fast can we produce such code and how fast can we run it. Scientific computing community even created their own language Julia that is easy to write and fast to execute.

Applying formal verification to scientific computing needs to solve the speed problem first and foremost. We can use it for constrain the AI generated code and thus have quicker confidence in the code that it is doing what we want. And we can also let the AI to do fearless and drastic optimizations to make the code run faster.

We need to find a balance between how quickly we produce the code and how strong formal guarantees about the code we provide. Let me demonstrate it on an example.

# Example: one dimensional crystal analysis

Let's write a program that computes the ground state energy of one dimensional crystal and computes how it changes based on the potential shape.

Mathematically we can express this as eigen value problem

<Schrodinger equation>

<bla bla bla ... describe the schroedinger example in SciLean with LaTeX math and make a connection to the Lean code>


# Why Lean?

You might be wondering why am I reimplementing everything in Lean. Woudn't it make sense to formally verify existing scientific computing libraries? This comes back to what I was trying to allude previously. Scientific computing software is computing only an approximation of the true answer. Formally verying any existing library would still require to write down the specification that connects the actual implementation to the mathematical ideal answers. I would argue that this is the main value that NumLean and SciLean provide. With the advances in AI the actual implementation is goint to hold very little if any value beause we can just regenerated with a press of a button. This sentiment is even reflected in how the code in SciLean is organized. The human facing files contain only the declarations of all the methods and theorems stating their properties and all other code, like the actual implementation, intermediate theorems and proofs are in `Internal/` forlders which are considered ephemeral code that can be just regenerated with a press of a button.

But can Lean be fast enough? I would say yes, if one knows how to write fast Lean code. Lean compiles down to C code and AI is very good at reading the generated code, making sure that unnecarary allocations are not happening, critical functions are inlined etc. I highly recommend reading this blog post (https://kim-em.github.io/blog/2026-7-24-why-lean-is-faster-than-rust/) by Kim Morison where she lets AI builds compression library in Lean that beats Rust implemented one. It is still not the faster library out there as we can't write vectorized code in Lean and <bla bla something that very soon we will be able to also reasong about FFI code which we can use for preformance critical parts and all that can be completely opaque to the user and fine tuned to the particular hardware>


# Conclusion


<I still need to thinkg about this>
