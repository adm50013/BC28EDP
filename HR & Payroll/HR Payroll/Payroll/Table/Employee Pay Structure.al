table 33066373 "Employee Pay Structure"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Employee No."; Code[20])
        {
            TableRelation = Employee."No.";
        }

        field(2; "Effective Date"; Date)
        {
        }

        field(3; "Structure Code"; Code[20])
        {
            TableRelation = "Salary Structure Header".Code;
            trigger OnValidate()
            begin
                AutoFillPayStructureLines();
            end;
        }

        field(4; "Active"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = Exist(Employee WHERE("No." = FIELD("Employee No."), Status = CONST(Active)));
        }
        field(10; "Name"; Text[250])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Full Name" where("No." = field("Employee No.")));
        }
    }

    keys
    {
        key(PK; "Employee No.", "Effective Date")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    var
        PayStruct: Record "Employee Pay Structure";
    begin
        PayStruct.Reset();
        PayStruct.SetRange("Employee No.", "Employee No.");
        PayStruct.SetRange("Effective Date", "Effective Date");

        if PayStruct.FindFirst() then
            Error('Pay structure already exists for this date');
    end;

    local procedure AutoFillPayStructureLines()
    var
        SalaryLine: Record "Salary Structure Line";
        PayLine: Record "Employee Pay Structure Line";
    begin
        // 🔴 Step 1: Delete existing lines
        PayLine.Reset();
        PayLine.SetRange("Employee No.", "Employee No.");
        PayLine.SetRange("Effective Date", "Effective Date");
        if PayLine.FindFirst() then
            if not Confirm('Lines already exist. Do you want to replace?') then
                exit;

        if PayLine.FindSet() then
            PayLine.DeleteAll();

        // 🔴 Step 2: Read Salary Structure Lines
        SalaryLine.Reset();
        SalaryLine.SetRange("Structure Code", "Structure Code");

        if SalaryLine.FindSet() then
            repeat
                PayLine.Init();
                PayLine."Employee No." := "Employee No.";
                PayLine."Effective Date" := "Effective Date";
                PayLine."Component Code" := SalaryLine."Component Code";

                // 🔹 Default amount logic
                if SalaryLine."Calculation Type" = SalaryLine."Calculation Type"::Fixed then
                    PayLine.Amount := SalaryLine.Value
                else
                    PayLine.Amount := 0; // Percentage → user or payroll will calculate

                PayLine.Insert();

            until SalaryLine.Next() = 0;
    end;

    trigger OnModify()
    begin
        CalcFields("Active");

        if not "Active" then
            Error('Employee is not active.');
    end;

    trigger OnDelete()
    var
        EmployeePayStructureLine: Record "Employee Pay Structure Line";
    begin
        EmployeePayStructureLine.SetRange("Employee No.", "Employee No.");
        EmployeePayStructureLine.SetRange("Effective Date", "Effective Date");
        EmployeePayStructureLine.DeleteAll(true);
    end;
}