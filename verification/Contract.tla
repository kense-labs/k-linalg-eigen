---- MODULE Contract ----
\* sync: 88a782cb0fdd6ea1816b2637b83dfeba6a414817
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:6@88a782c
\* anchor accepted: verification/model.k:6@88a782c
\* anchor post: verification/model.k:6@88a782c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,6,7,8,9,10,13,14}
Observed == {5,6,7,8,9,10,13,14}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:6@88a782c
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
