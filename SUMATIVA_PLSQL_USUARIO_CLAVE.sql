/* ============================================================
   SUMATIVA PL/SQL – CONSTRUYENDO UN BLOQUE PL/SQL SIMPLE
   Proceso: Generación automática de usuarios y claves
   Empresa: TRUCK RENTAL
   ============================================================ */

-- ============================================================
-- 1. TRUNCAR TABLA RESULTANTE USANDO SQL DINÁMICO
-- ============================================================
BEGIN
    EXECUTE IMMEDIATE 'TRUNCATE TABLE USUARIO_CLAVE';
END;
/
-- ============================================================
-- 2. BLOQUE PL/SQL ANÓNIMO
-- ============================================================
DECLARE
    /* --------------------------------------------------------
       Variables Bind y Escalares
       -------------------------------------------------------- */
    v_fecha_proceso      DATE := SYSDATE; -- Fecha de proceso (bind simulado)

    v_id_emp             EMPLEADO.ID_EMP%TYPE;
    v_run                EMPLEADO.NUMRUN_EMP%TYPE;
    v_dv                 EMPLEADO.DVRUN_EMP%TYPE;
    v_nombre             EMPLEADO.PNOMBRE_EMP%TYPE;
    v_ap_paterno         EMPLEADO.APPATERNO_EMP%TYPE;
    v_ap_materno         EMPLEADO.APMATERNO_EMP%TYPE;
    v_fecha_nac          EMPLEADO.FECHA_NAC%TYPE;
    v_fecha_contrato     EMPLEADO.FECHA_CONTRATO%TYPE;
    v_sueldo             EMPLEADO.SUELDO_BASE%TYPE;
    v_estado_civil       EMPLEADO.ID_ESTADO_CIVIL%TYPE;

    v_nombre_usuario     VARCHAR2(20);
    v_clave_usuario      VARCHAR2(20);
    v_nombre_completo    VARCHAR2(60);

    v_anios_trabajados   NUMBER;
    v_contador           NUMBER := 0;
    v_total_empleados    NUMBER;

BEGIN
    /* --------------------------------------------------------
       Obtención del total de empleados a procesar
       -------------------------------------------------------- */
    SELECT COUNT(*)
    INTO v_total_empleados
    FROM EMPLEADO
    WHERE ID_EMP BETWEEN 100 AND 320;

    /* --------------------------------------------------------
       Ciclo principal: procesamiento uno a uno de empleados
       -------------------------------------------------------- */
    FOR emp IN (
        SELECT *
        FROM EMPLEADO
        WHERE ID_EMP BETWEEN 100 AND 320
        ORDER BY ID_EMP
    ) LOOP

        v_contador := v_contador + 1;

        /* ----------------------------------------------------
           Asignación de valores desde la tabla EMPLEADO
           ---------------------------------------------------- */
        v_id_emp         := emp.ID_EMP;
        v_run            := emp.NUMRUN_EMP;
        v_dv             := emp.DVRUN_EMP;
        v_nombre         := emp.PNOMBRE_EMP;
        v_ap_paterno     := emp.APPATERNO_EMP;
        v_ap_materno     := emp.APMATERNO_EMP;
        v_fecha_nac      := emp.FECHA_NAC;
        v_fecha_contrato := emp.FECHA_CONTRATO;
        v_sueldo         := emp.SUELDO_BASE;
        v_estado_civil   := emp.ID_ESTADO_CIVIL;

        /* ----------------------------------------------------
           Cálculo de años trabajados en la empresa
           ---------------------------------------------------- */
        v_anios_trabajados :=
            TRUNC(MONTHS_BETWEEN(v_fecha_proceso, v_fecha_contrato) / 12);

        /* ----------------------------------------------------
           Construcción del nombre de usuario
           ---------------------------------------------------- */
        v_nombre_usuario :=
              LOWER(SUBSTR(v_nombre, 1, 1))
           || LOWER(SUBSTR(v_ap_paterno, 1, 3))
           || LOWER(SUBSTR(v_ap_materno, 1, 3));

        /* ----------------------------------------------------
           Construcción del nombre completo
           ---------------------------------------------------- */
        v_nombre_completo :=
              v_nombre || ' '
           || v_ap_paterno || ' '
           || v_ap_materno;

        /* ----------------------------------------------------
           Construcción de la clave del usuario
           ---------------------------------------------------- */
        v_clave_usuario :=
              TO_CHAR(v_run)
           || v_dv;

        /* ----------------------------------------------------
           Inserción de resultados en tabla USUARIO_CLAVE
           ---------------------------------------------------- */
        INSERT INTO USUARIO_CLAVE (
            ID_EMP,
            NUMRUN_EMP,
            DVRUN_EMP,
            NOMBRE_EMPLEADO,
            NOMBRE_USUARIO,
            CLAVE_USUARIO
        ) VALUES (
            v_id_emp,
            v_run,
            v_dv,
            v_nombre_completo,
            v_nombre_usuario,
            v_clave_usuario
        );

    END LOOP;

    /* --------------------------------------------------------
       Confirmación de transacciones
       -------------------------------------------------------- */
    IF v_contador = v_total_empleados THEN
        COMMIT;
    ELSE
        ROLLBACK;
    END IF;

END;
/
-- ============================================================
-- 3. CONSULTA DE VERIFICACIÓN
-- ============================================================
SELECT *
FROM USUARIO_CLAVE
ORDER BY ID_EMP;
