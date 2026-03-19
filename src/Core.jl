# Rule Core System

using BijectiveMorphisms

# ==== Steganographic Bundle ==== #
"""
    StegoBundle(payload, carrier)

Construct a StegoBundle to pass a payload and its carrier to the Emergent Steganography algorithm.

# Example
```julia
stego = StegoBundle("Hi", "Hello world! 🚀")

```

"""
struct StegoBundle{P,C}
    payload::P
    carrier::C
end

# ==== Rule Struct ==== #
struct Rule{B<:AbstractBijectiveMorphism}
    bijection::B
    id::String
end

"""
    Rule(id::String, f::Function, g::Function, A::Type{A}, B::Type{B})

Construct a reversible Rule, the building block of the Emergent Steganography algorithm.

# Returns
A Rule{BijectiveMorphism, String}

# Example
```julia
f = x -> x + 1
g = y -> y - 1
r = Rule("r", f, g, Int, Int)
r(128)   # returns 129
r.id  # returns "r"

```

"""
function Rule(id::String, f::Function, g::Function, ::Type{A}, ::Type{B}) where {A,B}
    Rule(BijectiveMorphism(f, g, A, B), id)
end

function (r::Rule)(x)
    r.bijection(x)
end

# ==== Rule Inverse ==== #
import BijectiveMorphisms: inverse
"""
    inverse(rule::Rule)

Construct the inverse transformation of a Rule.

# Returns
A Rule{BijectiveMorphism, String}

# Example
```julia
f = x -> x + 1
g = y -> y - 1
r = Rule("r", f, g, Int, Int)
inverse(r)  # returns Rule("(r)⁻¹", g, f, Int, Int)
inverse(r)(128)   # returns 127
r.id  # returns "(r)⁻¹"

```

"""
function inverse(r::Rule)::Rule
    Rule(inverse(r.bijection), string("(", r.id, ")⁻¹"))
end

# ==== Rule Chain ==== #
"""
    chain(r1::Rule, other_rules::...)

Compose multiple rules and ensure the type match for each domain/codomain.

# Returns
A Rule{BijectiveMorphism, String}

# Example
```julia
r1 = Rule("r1", f, g, Int, String)
r2 = Rule("r2", h, i, String, Float64)
r3 = Rule("r3", k, l, Float64, String)
chain(r1,r2,r3)  # returns Rule("r1 → r2 → r3", k∘h∘f, g∘i∘l, Int, String)

```

"""
function chain(r1::Rule, rest::Rule...)::Rule
    rc = r1.bijection
    chain_id = r1.id
    for rule in rest
        rc = rule.bijection ∘ rc
        chain_id = string(chain_id, " → ", rule.id)
    end
    Rule(rc, chain_id)
end
import Base: ∘
function(∘)(r2::Rule,r1::Rule)
    chain(r1, r2)
end

# ==== Rule Chain Struct ==== #
struct RuleChainPrint{K}
    key::K
    payload_chain::Rule
    carrier_chain::Rule
    merger_rule::Rule
end

# ==== Encode payload into carrier via Emergent Steganography ==== #
"""
    applyEmergentSteganography(payload_chain::Rule, carrier_chain::Rule, merger_rule::Rule, input::StegoBundle)

Apply the Emergent Steganography algorithm to a StegoBundle through a Rule Chain.

# Arguments
- payload_chain::Rule — Rule encoding the payload through composed transformations
- carrier_chain::Rule — Rule encoding the carrier through composed transformations
- merger_rule::Rule — Rule that encode the transformed payload into the carrier
- input::StegoBundle — StegoBundle containing the payload and carrier to encode

# Returns
A RuleChainPrint that gives the Rule Chain, which serves as the emergent steganographic key. 

# Example
```julia

stego = StegoBundle("hi", "Hello world")
applyEmergentSteganography(r_alp, r_b64, r_merger, stego)  
# returns Rule Chain: [r_alp] × [r_b64] → [r_merger], Key: d2

```

"""
function applyEmergentSteganography(payload_chain::Rule, carrier_chain::Rule, merger_rule::Rule, input::StegoBundle)::RuleChainPrint
    payload_transform = payload_chain(input.payload)
    carrier_transform = carrier_chain(input.carrier)
    stego_key = merger_rule(StegoBundle(payload_transform, carrier_transform)).payload
    RuleChainPrint(stego_key, payload_chain, carrier_chain, merger_rule)
end

# ==== Decode payload from carrier and rule chain+key via Emergent Steganography ==== #
"""
    reverseEmergentSteganography(rule_chain::RuleChainPrint, carrier)

Decode the hidden payload from a carrier and its corresponding Rule Chain.

# Returns
The payload encoded via Emergent Steganography.

# Example
```julia
stego = StegoBundle("hi", "Hello world")
rule_chain = applyEmergentSteganography(r_alp, r_b64, r_merger, stego)

reverseEmergentSteganography(rule_chain, "Hello world")  # returns "hi"
```

"""
function reverseEmergentSteganography(rule_chain::RuleChainPrint, carrier)
    reversed_merger = inverse(rule_chain.merger_rule)(StegoBundle(rule_chain.key, rule_chain.carrier_chain(carrier)))
    inverse(rule_chain.payload_chain)(reversed_merger.payload)
end

