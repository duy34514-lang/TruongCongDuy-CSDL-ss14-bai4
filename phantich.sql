USE RikkeiClinicDB;

delimiter //
create procedure wallet_payment (in p_patient_id int, in p_price_payment decimal(18,2))
begin
declare v_current_balance decimal(18,2);
start transaction;
select balance into v_current_balance 
from Wallets
where patient_id = p_patient_id 
for update;
if v_current_balance < p_price_payment then 
	rollback;
	signal sqlstate '45000' set message_text = 'loi khong du so du';
else 
	update Wallets
    set balance = balance - p_price_payment
    where patient_id = p_patient_id ;
    
    update Patient_Invoices
    set total_due = total_due - p_price_payment
    where patient_id = p_patient_id ;
    commit;
end if;

end 
// delimiter ;