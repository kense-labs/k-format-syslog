---- MODULE Contract ----
\* sync: b157f3a95418f6d494cdf0c286ba8e0e2ddd9f89
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@b157f3a
\* anchor accepted: verification/model.k:5@b157f3a
\* anchor post: verification/model.k:5@b157f3a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,8,12}
Observed == {4,8,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@b157f3a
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
