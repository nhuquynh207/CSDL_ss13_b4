-- THIẾT KẾ GIAO TIẾP PROCEDURE
-- Procedure Master:
-- IN:p_patient_id,p_new_dept_id
-- OUT:p_new_bed_id,p_message

-- Procedure phụ FindAvailableBed:
-- IN:p_dept_id
-- OUT:p_bed_id
-- Procedure Master sẽ dùng OUT parameter để nhận mã giường từ Procedure phụ trả về.

DROP PROCEDURE FindAvailableBed;
DROP PROCEDURE  TransferPatientBed;

DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN

    SELECT bed_id
    INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id
      AND patient_id IS NULL
    LIMIT 1;

END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE TransferPatientBed(
    IN p_patient_id INT,
    IN p_new_dept_id INT,
    OUT p_new_bed_id INT,
    OUT p_message VARCHAR(200)
)
BEGIN

    DECLARE v_old_bed_id INT;
    DECLARE v_completed_count INT;
    DECLARE v_dept_name VARCHAR(100);
    
    SET p_new_bed_id = NULL;
    SELECT dept_name
    INTO v_dept_name
    FROM Departments
    WHERE dept_id = p_new_dept_id;

    IF v_dept_name IS NULL THEN
        SET p_message = 'Từ chối: Khoa không tồn tại';
    ELSE
        SELECT COUNT(*)
        INTO v_completed_count
        FROM Appointments
        WHERE patient_id = p_patient_id
          AND status = 'Completed';

        IF v_completed_count > 0 THEN

            SET p_message = 'Từ chối: Bệnh nhân đã xuất viện';

        ELSE
            CALL FindAvailableBed(
                p_new_dept_id,
                p_new_bed_id
            );

            IF p_new_bed_id IS NULL THEN

                SET p_message = CONCAT(
                    'Từ chối: Khoa ',
                    v_dept_name,
                    ' đã hết giường'
                )

            ELSE

                SELECT bed_id
                INTO v_old_bed_id
                FROM Beds
                WHERE patient_id = p_patient_id
                LIMIT 1;

                UPDATE Beds
                SET patient_id = NULL
                WHERE bed_id = v_old_bed_id;

                UPDATE Beds
                SET patient_id = p_patient_id
                WHERE bed_id = p_new_bed_id;
                SET p_message = 'Chuyển giường thành công';

            END IF;
        END IF;

    END IF;
END //

DELIMITER ;

-- KIỂM THỬ

CALL TransferPatientBed(1,2,@new_bed,@msg);
SELECT @new_bed, @msg;


CALL TransferPatientBed(1,3,@new_bed,@msg);
SELECT @new_bed, @msg;

CALL TransferPatientBed(2,1,@new_bed,@msg);
SELECT @new_bed, @msg;

CALL TransferPatientBed(1,999,@new_bed,@msg);
SELECT @new_bed, @msg;