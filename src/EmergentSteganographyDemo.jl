"""
    EmergentSteganographyDemo.jl

This package implements a proof-of-concept for the **Emergent Steganography Framework**, a method to hide a payload into a carrier via the composition of reversible rules. The composition is named _Rule Chain_ and serves as the steganographic key.

While this package rests as a **prototype**, it provides the basic primitives to compose your own rule chains and the methods to encode/decode a payload.
"""
module EmergentSteganographyDemo

include("Core.jl")
include("RuleLibrary.jl")
include("Show.jl")

export StegoBundle,
       Rule,
       applyEmergentSteganography,
       reverseEmergentSteganography,
       inverse,
       chain,
       r_alp,
       r_sta,
       r_b64,
       r_merger,
       r_id_string
end
