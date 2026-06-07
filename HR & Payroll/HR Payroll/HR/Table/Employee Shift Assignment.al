table 33066359 "Employee Shift Assignment"
{
    Caption = 'Employee Shift Assignment';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Employee No."; Code[20])
        {
            TableRelation = Employee;
            Editable = false;
            // trigger OnValidate()
            // var
            //     Emp: Record Employee;
            //     HRGroup: Record "HR Group";
            // begin
            //     if emp.Get("Employee No.") then begin
            //         if HRGroup.Get(emp."HR Group Code") then
            //             "Default Shift" := HRGroup."Shift Code";
            //     end;

            // end;
        }
        field(2; "HR Group"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."HR Group Code" where("No." = field("Employee No.")));
        }
        field(3; "Default Shift"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("HR Group"."Shift Code"
        where(Code = field("HR Group")));
        }
        field(4; "From Date"; Date) { }

        field(5; "To Date"; Date) { }

        field(6; "Shift Code"; Code[20])
        {
            TableRelation = "Shift Master";
        }
    }

    keys
    {
        key(PK; "Employee No.", "From Date")
        {
            Clustered = true;
        }
    }
}