# Rule Library

using Base64

# ==== Rules ==== #
# Lowercase String to alphabet index
const alphabet_to_index = Dict{Char, Int}(
                      ' ' => 27,
                      'a' => 1,
                      'b' => 2,
                      'c' => 3,
                      'd' => 4,
                      'e' => 5,
                      'f' => 6,
                      'g' => 7,
                      'h' => 8,
                      'i' => 9,
                      'j' => 10,
                      'k' => 11,
                      'l' => 12,
                      'm' => 13,
                      'n' => 14,
                      'o' => 15,
                      'p' => 16,
                      'q' => 17,
                      'r' => 18,
                      's' => 19,
                      't' => 20,
                      'u' => 21,
                      'v' => 22,
                      'w' => 23,
                      'x' => 24,
                      'y' => 25,
                      'z' => 26
                     )
const index_to_alphabet = Dict{Int, Char}(
                      27 => ' ',
                      1 => 'a',
                      2 => 'b',
                      3 => 'c',
                      4 => 'd',
                      5 => 'e',
                      6 => 'f',
                      7 => 'g',
                      8 => 'h',
                      9 => 'i',
                      10 => 'j',
                      11 => 'k',
                      12 => 'l',
                      13 => 'm',
                      14 => 'n',
                      15 => 'o',
                      16 => 'p',
                      17 => 'q',
                      18 => 'r',
                      19 => 's',
                      20 => 't',
                      21 => 'u',
                      22 => 'v',
                      23 => 'w',
                      24 => 'x',
                      25 => 'y',
                      26 => 'z'
                     )
function stringToAlphabetIndex_forward(str::String)::Vector{Int}
    map(x -> get(alphabet_to_index, x, 27), map(only, split(lowercase(str), "")))
end
function stringToAlphabetIndex_backward(arr::Vector{Int})::String
    join(map(x -> get(index_to_alphabet, x, " "), arr))
end

"""
    r_alp(str::String)

Transform a string of latin charaters into an array of alphabetical indexes (integers). 

# Returns
A Vector{Int64} of alphabetical indexes.

# Example
```julia
r_alp("hello world")  # returns [8, 5, 12, 12, 15, 27, 23, 15, 18, 12, 4]
inverse(r_alp)([8, 5, 12, 12, 15, 27, 23, 15, 18, 12, 4])  # returns "hello world"
```
"""
r_alp = Rule(
             "r_alp",
             stringToAlphabetIndex_forward, 
             stringToAlphabetIndex_backward,
             String,
             Vector{Int}
            )

# String to ASCII
function stringToAscii_forward(str::String)::Vector{Int}
    map(x -> Int(x), map(only, split(str, "")))
end
function stringToAscii_backward(arr::Vector{Int})::String
    join(map(x -> Char(x), arr))
end
"""
    r_sta(str::String)

Transform a string into an array of ASCII codes (integers). 

# Returns
A Vector{Int64} of ASCII codes.

# Example
```julia
r_sta("Hello world! 🚀")  # returns [72, 101, 108, 108, 111, 32, 119, 111, 114, 108, 100, 33, 32, 128640]
inverse(r_alp)([72, 101, 108, 108, 111, 32, 119, 111, 114, 108, 100, 33, 32, 128640])  # returns "Hello world! 🚀"
```
"""
r_sta = Rule(
             "r_sta",
              stringToAscii_forward, 
              stringToAscii_backward,
              String,
              Vector{Int}
            )

# String to Bytecode64
function stringToBytecode64_forward(str::String)::String
    base64encode(str)
end
function stringToBytecode64_backward(str::String)::String
    String(base64decode(str))
end
"""
    r_b64(str::String)

Transform a string into a base64 bytecode. 

# Returns
A String of base64 bytecode.

# Example
```julia
r_b64("Hello world! 🚀")  # returns "SGVsbG8gd29ybGQhIPCfmoA="
inverse(r_b64)("SGVsbG8gd29ybGQhIPCfmoA=")  # returns "Hello world! 🚀"
```
"""
r_b64 = Rule(
             "r_b64",
              stringToBytecode64_forward, 
              stringToBytecode64_backward,
              String,
              String
            )

# Merger Rule
# ====== Helper function ======= #
function recursive_string_map(carrier::String, stego_map = "")::String
    if (isempty(carrier)) return stego_map end
    stego_map = string(stego_map, carrier[1])
    truncated_string = replace(carrier, carrier[1] => "")
    recursive_string_map(truncated_string, stego_map)
end
# ==== Merger ==== #
function merger_forward(input::StegoBundle{Vector{Int},String})::StegoBundle{String, String}
    stego_map = recursive_string_map(input.carrier)
    key = ""
    for i in input.payload
        key = string(key, stego_map[i])
    end
    StegoBundle(key, input.carrier)
end
function merger_backward(output::StegoBundle{String,String})::StegoBundle{Vector{Int}, String}
    stego_map = recursive_string_map(output.carrier)
    reversed_key = Vector{Int}([])
    for i in output.payload
        push!(reversed_key, findfirst(i, stego_map)) 
    end
    StegoBundle(reversed_key, output.carrier)
end
"""
    r_merger(input::StegoBundle{Vector{Int64, String}})

1. Create a map between a carrier (String) and the positional index of the first occurence of each charater of that carrier.
2. Encode the payload (Vector{Int64}) into that map by matching the payload's elements to the corresponding mapped elements from the carrier. 

# Returns
A StegoBundle{Vector{Int64},String} containing the encoded payload and the carrier.

# Example
```julia
stego = StegoBundle([8, 9], "Hello world! 🚀")
r_merger(stego)  # returns StegoBundle("d!", "Hello world! 🚀")
inverse(r_merger)(StegoBundle("d!", "Hello world! 🚀"))  # returns StegoBundle([8, 9], "Hello world! 🚀")
```
"""
r_merger = Rule(
                "r_merger",
                merger_forward, 
                merger_backward,
                StegoBundle{Vector{Int},String},
                StegoBundle{String, String}
               )

# Identity
function identity(input::String)::String
    input
end

"""
    r_id_string(str::String)

Returns the String input as is

# Example
```julia
r_id_string("Hello world! 🚀")  # returns "Hello world! 🚀"
inverse(r_id_string)("Hello world! 🚀")  # returns "Hello world! 🚀"
```
"""
r_id_string = Rule(
                   "r_id_string",
                   identity,
                   identity,
                   String,
                   String
                  )
