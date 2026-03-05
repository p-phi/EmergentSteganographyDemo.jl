function Base.show(io::IO, b::RuleChainPrint)
    print(io, string("Rule Chain: [", 
                     b.payload_chain.id, 
                     "] × [", 
                     b.carrier_chain.id, 
                     "] → [",  
                     b.merger_rule.id, 
                     "], Key: ", 
                     b.key 
                    ))
end

