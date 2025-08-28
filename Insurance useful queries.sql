-- Useful queries

-- Active policies of a client
SELECT p.policy_id, p.policy_number, i.type_name, p.start_date, p.end_date, 
       p.coverage_amount, p.premium_amount
FROM insurance_type i JOIN policy p ON i.type_id = p.type_id
WHERE p.client_id=1 AND p.status='active';

-- Policies expiring within 30 days
SELECT p.policy_id, p.policy_number, c.first_name, c.last_name, c.phone_number, 
       i.type_name, p.end_date, p.premium_amount
FROM client c 
JOIN policy p ON c.client_id=p.client_id 
JOIN insurance_type i ON i.type_id=p.type_id
WHERE p.status='active' AND p.end_date BETWEEN CURRENT_DATE AND CURRENT_DATE+INTERVAL '30 days'
ORDER BY p.end_date;

-- Claims summary by type
SELECT i.type_name, COUNT(cl.claim_id) total_claims, SUM(cl.claim_amount) total_claim_amount,
       AVG(cl.claim_amount) average_claim_amount
FROM insurance_type i 
JOIN policy p ON i.type_id=p.type_id 
JOIN claim cl ON p.policy_id=cl.policy_id
GROUP BY i.type_name
ORDER BY total_claim_amount DESC;

-- Pending payments
SELECT pay.payment_id, c.first_name, c.last_name, pol.policy_number, i.type_name, pay.amount, pay.due_date
FROM insurance_type i 
JOIN policy pol ON i.type_id=pol.type_id
JOIN client c ON pol.client_id=c.client_id 
JOIN payment pay ON pol.policy_id=pay.policy_id
WHERE pay.status='pending'
ORDER BY pay.due_date;

-- Agent performance
SELECT a.agent_id, a.first_name, a.last_name, COUNT(p.policy_id) total_policies,
       SUM(p.premium_amount) total_premium,
       ROUND(SUM(p.premium_amount)*a.commission_rate/100,2) total_commission
FROM agent a 
LEFT JOIN policy p ON p.agent_id=a.agent_id AND p.status='active'
GROUP BY a.agent_id,a.first_name,a.last_name
ORDER BY total_premium DESC;

-- Claim ratio > 50%
SELECT p.policy_id, p.policy_number, c.first_name, c.last_name, i.type_name, 
       p.premium_amount, sub.total_claim_amount,
       ROUND(sub.total_claim_amount/p.coverage_amount*100,2) claim_ratio
FROM policy p
JOIN client c ON p.client_id=c.client_id
JOIN insurance_type i ON i.type_id=p.type_id
JOIN (SELECT policy_id, SUM(claim_amount) total_claim_amount 
        FROM claim WHERE status IN('approved','paid') GROUP BY policy_id) sub
     ON sub.policy_id=p.policy_id
WHERE sub.total_claim_amount/p.coverage_amount>0.5
ORDER BY claim_ratio DESC;

-- Claim frequency per city
SELECT c.city, COUNT(p.policy_id) total_policies, COUNT(cl.claim_id) total_claims,
       ROUND(COUNT(cl.claim_id)::numeric/COUNT(p.policy_id)::numeric,4) claim_frequency,
       AVG(p.risk_factor) average_risk_factor
FROM client c 
JOIN policy p ON c.client_id=p.client_id
LEFT JOIN claim cl ON p.policy_id=cl.policy_id
GROUP BY c.city
ORDER BY claim_frequency DESC;

-- Policy with claims and payments
SELECT p.policy_id, p.policy_number, p.status,
       c.first_name||' '||c.last_name client_name, c.phone_number client_phone,
       i.type_name insurance_type, a.first_name||' '||a.last_name agent_name,
       p.start_date,p.end_date,p.premium_amount,p.coverage_amount,
       (SELECT COUNT(*) FROM claim cl WHERE cl.policy_id=p.policy_id) claims_count,
       (SELECT COALESCE(SUM(amount),0) FROM payment pay WHERE pay.policy_id=p.policy_id AND pay.status='completed') total_paid
FROM policy p
JOIN client c ON p.client_id=c.client_id
JOIN insurance_type i ON p.type_id=i.type_id
JOIN agent a ON p.agent_id=a.agent_id
WHERE p.policy_id=1;

-- Overdue payments
SELECT pay.payment_id,c.first_name,c.last_name,pol.policy_number,
       pay.amount,pay.due_date,CURRENT_DATE-pay.due_date days_overdue
FROM payment pay
JOIN policy pol ON pay.policy_id=pol.policy_id
JOIN client c ON pol.client_id=c.client_id
WHERE pay.status='pending' AND pay.due_date<CURRENT_DATE
ORDER BY days_overdue DESC;

-- Active policies with no claims
SELECT p.policy_id,p.policy_number,c.first_name,c.last_name,i.type_name,p.start_date,p.premium_amount
FROM policy p 
JOIN client c ON p.client_id=c.client_id
JOIN insurance_type i ON p.type_id=i.type_id
LEFT JOIN claim cl ON cl.policy_id=p.policy_id
WHERE p.status='active' AND cl.claim_id IS NULL;