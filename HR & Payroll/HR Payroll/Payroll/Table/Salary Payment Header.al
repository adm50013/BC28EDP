table 33066397 "Salary Payment Header"
{
    fields
    {
        field(1; "Payment No."; Code[20]) { }
        field(2; "Salary Cycle Code"; Code[20])
        {
            TableRelation = "Payroll Salary Cycle"."Cycle Code";
            trigger OnValidate()
            var
                PayrollHeader: Record "Payroll Header";
            begin
                Clear("Payroll No.");

                PayrollHeader.Reset();
                PayrollHeader.SetRange("Salary Cycle Code", "Salary Cycle Code");
                PayrollHeader.SetRange(Status, PayrollHeader.Status::Posted);

                if not PayrollHeader.FindFirst() then
                    Error(
                        'No posted payroll exists for salary cycle %1.',
                        "Salary Cycle Code");

                "Payroll No." := PayrollHeader."Payroll No.";
            end;
        }

        field(3; "Posting Date"; Date) { }

        field(4; "Bank Account No."; Code[20])
        {
            TableRelation = "Bank Account";
        }

        field(5; Status; Option)
        {
            OptionMembers = Open,Calculated,Posted;
        }

        field(6; "Total Amount"; Decimal)
        {
            Editable = false;
        }

        field(7; "Total Employees"; Integer)
        {
            Editable = false;
        }

        field(8; "Document No."; Code[20]) { }
        field(20; "Payroll No."; Code[20])
        {
            TableRelation = "Payroll Header"."Payroll No.";
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Payment No.")
        {
            Clustered = true;
        }
    }
    trigger OnInsert()
    var
        PayrollSetup: Record "HRPayroll Setup";
        NoSeries: Codeunit "No. Series";
    begin
        "Posting Date" := WorkDate();
        if "Payment No." = '' then begin
            PayrollSetup.Get();

            PayrollSetup.TestField("Salary Payment No. Series");

            "Payment No." :=
                NoSeries.GetNextNo(
                    PayrollSetup."Salary Payment No. Series",
                    WorkDate());
        end;
    end;

    trigger OnDelete()
    var
        SalaryPaymentLine: Record "Salary Payment Line";
    begin
        if Rec.Status = Rec.Status::Posted then
            Error('Posted salary payment documents cannot be deleted.');

        if not Confirm(
            'Salary Payment %1 will be permanently deleted. This action cannot be undone. Do you want to continue?',
            false,
            Rec."Payment No.")
        then
            Error('Delete operation cancelled.');

        SalaryPaymentLine.SetRange("Payment No.", Rec."Payment No.");
        SalaryPaymentLine.DeleteAll();
    end;
}