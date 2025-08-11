       IDENTIFICATION DIVISION.
       PROGRAM-ID. DATA-VALIDATOR.
       AUTHOR. DESENVOLVEDOR.
       DATE-WRITTEN. 2025-01-08.
       
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RAW-DATA-FILE ASSIGN TO "RAW_DATA.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT VALID-DATA-FILE ASSIGN TO "VALID_DATA.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT ERROR-REPORT-FILE ASSIGN TO "ERROR_REPORT.RPT"
               ORGANIZATION IS LINE SEQUENTIAL.
       
       DATA DIVISION.
       FILE SECTION.
       FD RAW-DATA-FILE.
       01 RAW-RECORD.
           05 RAW-ID             PIC X(10).
           05 RAW-NAME           PIC X(30).
           05 RAW-BIRTHDATE      PIC X(8).
           05 RAW-SALARY         PIC X(10).
           05 RAW-EMAIL          PIC X(40).
       
       FD VALID-DATA-FILE.
       01 VALID-RECORD.
           05 VAL-ID             PIC X(10).
           05 VAL-NAME           PIC X(30).
           05 VAL-BIRTHDATE      PIC 9(8).
           05 VAL-SALARY         PIC 9(8)V99.
           05 VAL-EMAIL          PIC X(40).
       
       FD ERROR-REPORT-FILE.
       01 ERROR-REPORT-LINE    PIC X(132).
       
       WORKING-STORAGE SECTION.
       01 WS-EOF-RAW-DATA      PIC X VALUE 'N'.
       01 WS-RECORD-COUNT      PIC 9(5) VALUE ZERO.
       01 WS-ERROR-COUNT       PIC 9(5) VALUE ZERO.
       
       01 WS-ERROR-MESSAGE     PIC X(80).
       
       01 WS-REPORT-HEADER.
           05 FILLER             PIC X(40) VALUE SPACES.
           05 FILLER             PIC X(30) VALUE "RELATORIO DE ERROS DE VALIDACAO".
           05 FILLER             PIC X(62) VALUE SPACES.
       
       01 WS-COLUMN-HEADER.
           05 FILLER             PIC X(10) VALUE "ID".
           05 FILLER             PIC X(30) VALUE "NOME".
           05 FILLER             PIC X(10) VALUE "DATA NASC.".
           05 FILLER             PIC X(10) VALUE "SALARIO".
           05 FILLER             PIC X(40) VALUE "EMAIL".
           05 FILLER             PIC X(20) VALUE "ERRO".
       
       01 WS-ERROR-DETAIL-LINE.
           05 EDL-ID             PIC X(10).
           05 EDL-NAME           PIC X(30).
           05 EDL-BIRTHDATE      PIC X(8).
           05 EDL-SALARY         PIC X(10).
           05 EDL-EMAIL          PIC X(40).
           05 EDL-ERROR-MSG      PIC X(20).
       
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM INITIALIZE-PROGRAM.
           PERFORM PROCESS-RECORDS UNTIL WS-EOF-RAW-DATA = 'Y'.
           PERFORM FINALIZE-PROGRAM.
           STOP RUN.
       
       INITIALIZE-PROGRAM.
           OPEN INPUT RAW-DATA-FILE.
           OPEN OUTPUT VALID-DATA-FILE.
           OPEN OUTPUT ERROR-REPORT-FILE.
           
           MOVE WS-REPORT-HEADER TO ERROR-REPORT-LINE.
           WRITE ERROR-REPORT-LINE.
           MOVE SPACES TO ERROR-REPORT-LINE.
           WRITE ERROR-REPORT-LINE.
           MOVE WS-COLUMN-HEADER TO ERROR-REPORT-LINE.
           WRITE ERROR-REPORT-LINE.
           MOVE SPACES TO ERROR-REPORT-LINE.
           WRITE ERROR-REPORT-LINE.
       
       PROCESS-RECORDS.
           READ RAW-DATA-FILE
               AT END MOVE 'Y' TO WS-EOF-RAW-DATA
               NOT AT END PERFORM VALIDATE-AND-NORMALIZE
           END-READ.
       
       VALIDATE-AND-NORMALIZE.
           ADD 1 TO WS-RECORD-COUNT.
           MOVE SPACES TO WS-ERROR-MESSAGE.
           
           *> Validação de ID: deve ser numérico
           IF RAW-ID IS NOT NUMERIC
               MOVE "ID INVALIDO" TO WS-ERROR-MESSAGE
           END-IF.
           
           *> Validação de Data de Nascimento: deve ser YYYYMMDD e numérica
           IF RAW-BIRTHDATE IS NOT NUMERIC OR RAW-BIRTHDATE(1:4) < "1900" OR RAW-BIRTHDATE(5:2) > "12" OR RAW-BIRTHDATE(7:2) > "31"
               IF WS-ERROR-MESSAGE = SPACES
                   MOVE "DATA NASC. INVALIDA" TO WS-ERROR-MESSAGE
               ELSE
                   STRING WS-ERROR-MESSAGE DELIMITED BY SIZE
                          ", DATA NASC. INVALIDA" DELIMITED BY SIZE
                          INTO WS-ERROR-MESSAGE
                   END-STRING
               END-IF
           END-IF.
           
           *> Validação de Salário: deve ser numérico
           IF RAW-SALARY IS NOT NUMERIC
               IF WS-ERROR-MESSAGE = SPACES
                   MOVE "SALARIO INVALIDO" TO WS-ERROR-MESSAGE
               ELSE
                   STRING WS-ERROR-MESSAGE DELIMITED BY SIZE
                          ", SALARIO INVALIDO" DELIMITED BY SIZE
                          INTO WS-ERROR-MESSAGE
                   END-STRING
               END-IF
           END-IF.
           
           *> Validação de Email: deve conter '@' e '.'
           IF RAW-EMAIL DOES NOT CONTAIN "@" OR RAW-EMAIL DOES NOT CONTAIN "."
               IF WS-ERROR-MESSAGE = SPACES
                   MOVE "EMAIL INVALIDO" TO WS-ERROR-MESSAGE
               ELSE
                   STRING WS-ERROR-MESSAGE DELIMITED BY SIZE
                          ", EMAIL INVALIDO" DELIMITED BY SIZE
                          INTO WS-ERROR-MESSAGE
                   END-STRING
               END-IF
           END-IF.
           
           IF WS-ERROR-MESSAGE = SPACES
               *> Normalização e escrita no arquivo de dados válidos
               MOVE RAW-ID TO VAL-ID.
               MOVE RAW-NAME TO VAL-NAME.
               MOVE RAW-BIRTHDATE TO VAL-BIRTHDATE.
               COMPUTE VAL-SALARY = FUNCTION NUMVAL(RAW-SALARY) / 100. *> Assumindo 2 casas decimais implícitas
               MOVE RAW-EMAIL TO VAL-EMAIL.
               WRITE VALID-RECORD.
           ELSE
               *> Escrever no relatório de erros
               ADD 1 TO WS-ERROR-COUNT.
               MOVE RAW-ID TO EDL-ID.
               MOVE RAW-NAME TO EDL-NAME.
               MOVE RAW-BIRTHDATE TO EDL-BIRTHDATE.
               MOVE RAW-SALARY TO EDL-SALARY.
               MOVE RAW-EMAIL TO EDL-EMAIL.
               MOVE WS-ERROR-MESSAGE TO EDL-ERROR-MSG.
               MOVE WS-ERROR-DETAIL-LINE TO ERROR-REPORT-LINE.
               WRITE ERROR-REPORT-LINE.
           END-IF.
       
       FINALIZE-PROGRAM.
           CLOSE RAW-DATA-FILE.
           CLOSE VALID-DATA-FILE.
           CLOSE ERROR-REPORT-FILE.
           
           DISPLAY "PROCESSAMENTO DE DADOS CONCLUIDO."
           DISPLAY "TOTAL DE REGISTROS PROCESSADOS: " WS-RECORD-COUNT.
           DISPLAY "REGISTROS COM ERRO: " WS-ERROR-COUNT.
           DISPLAY "REGISTROS VALIDOS: " (WS-RECORD-COUNT - WS-ERROR-COUNT).


