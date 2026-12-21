---- MODULE Contract ----
\* sync: 2b2d8b74f326dd057bb71e6187498b99a3788c30
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@2b2d8b7
\* anchor accepted: verification/model.k:5@2b2d8b7
\* anchor post: verification/model.k:5@2b2d8b7
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {8,12}
Observed == {8,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@2b2d8b7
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
