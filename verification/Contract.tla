---- MODULE Contract ----
\* sync: 1d0369526338176ef2a31c9404f269c9f98d6a11
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:6@1d03695
\* anchor accepted: verification/model.k:6@1d03695
\* anchor post: verification/model.k:6@1d03695
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,6,7,8,9,10,13,14}
Observed == {5,6,7,8,9,10,13,14}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:6@1d03695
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
