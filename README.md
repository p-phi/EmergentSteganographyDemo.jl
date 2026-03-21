# EmergentSteganographyDemo.jl [![Build Status](https://github.com/p-phi/EmergentSteganographyDemo.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/p-phi/EmergentSteganographyDemo.jl/actions/workflows/CI.yml?query=branch%3Amain) [![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.18891284.svg)](https://doi.org/10.5281/zenodo.18891284)

> Here I am.  
> If you know the route,  
> You'll find my home.

---

## Introduction

This package implements a proof-of-concept for the **Emergent Steganography Framework**, a method to hide a payload into a carrier via the composition of reversible rules. The composition is named _Rule Chain_ and serves as the steganographic key.

While this package rests as a **prototype**, it provides the basic primitives to compose your own rule chains and the methods to encode/decode a payload.

## ✨ Features

- Encode/decode a payload into/from a carrier
- Create your own reversible rules
- Compose your rule chains
- Ready-to-use rules
- Docstrings with working examples

## 📦 Installation

```julia
using Pkg
Pkg.add("https://github.com/p-phi/EmergentSteganographyDemo.jl.git")
```

## 🚀 Quick start

```julia
using EmergentSteganographyDemo
```

Bundle the payload and the carrier.

```julia
stego = StegoBundle("hi", "Hello world")
```

Generates a rule chain from reversible rules and the bundle (payload + carrier).

```julia
rule_chain = applyEmergentSteganography(r_alp, r_b64, r_merger, stego)
```

Use the rule chain and the carrier to uncover the secret payload.

```julia
reverseEmergentSteganography(rule_chain, "Hello world")
# returns "hi"
```

## Create your own rules

```julia
f = x -> x + 1
g = y -> y - 1

r = Rule("r", f, g, Int, Int)

r(128)
# returns 129

r.id
# returns "r"

```

## Compose your rule chains

```julia
r1 = Rule("r1", f, g, Int, String)
r2 = Rule("r2", h, i, String, Float64)
r3 = Rule("r3", k, l, Float64, String)

chain(r1,r2,r3)
# returns Rule("r1 → r2 → r3", k∘h∘f, g∘i∘l, Int, String)

```

## Use the rules from the demo library

```julia
?r_alp
?r_sta
?r_b64
?r_merger
?r_id_string

```

## Conceptual inspiration

The conceptual inspiration behind EmergentSteganographyDemo.jl is the _Emergent Steganography Framework_.

A more detailed description of the framework is available on [Zenodo](https://zenodo.org/records/18891284?token=eyJhbGciOiJIUzUxMiJ9.eyJpZCI6IjUxZWZkMDQ0LWU2ZDUtNDQ1YS1hMzMxLTY1OWY0NmVmYjg0MiIsImRhdGEiOnt9LCJyYW5kb20iOiI1NTBjNWI5YzRkNjU2NTE3N2YyNWZiNzJhOGJkYzliMSJ9._2VNB3LxjA7eNt8neOiZhwa5l3o3USlDVNHZ3b-uJ4q_sIVpMjaHqa7ZO6xqChAp_UY0FMzviCsQEyjKoottgg).

## 🤝 Contributing

Issues and PRs are welcome.

## 📄 License

Copyright 2026 P. Phi

This product is licensed under the Apache License, Version 2.0.
See the LICENSE file for details.
