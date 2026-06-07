table 33066393 "Payroll Variable Entry"
{
    DataClassification = CustomerContent;

    fields
    {

        field(1; "Salary Cycle Code"; Code[20])
        {
            TableRelation = "Payroll Salary Cycle"."Cycle Code";
            trigger OnValidate()
            var
                PayrollSalaryCycleRec: Record "Payroll Salary Cycle";
                PayrollVariavleEntryLine: Record "Payroll Variable Entry Line";

            begin
                if PayrollSalaryCycleRec.Get("Salary Cycle Code") then begin
                    Year := PayrollSalaryCycleRec.Year;
                    Month := PayrollSalaryCycleRec."Month No.";
                    "Payroll Start Date" := PayrollSalaryCycleRec."Start Date";
                    "Payroll End Date" := PayrollSalaryCycleRec."End Date";
                end;

            end;
        }
        field(2; Month; Integer)
        {

        }
        field(6; Year; Integer)
        {

        }

        field(4; Status; Option)
        {
            OptionMembers = Open,Processing,Processed,Posted;
        }

        field(5; "Posting Date"; Date) { Editable = false; }
        field(10; "No. Series"; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(11; "Payroll Start Date"; Date)
        {

        }
        field(12; "Payroll End Date"; Date)
        {

        }
        field(13; "Componant Code"; Code[20])
        {
            TableRelation = "Salary Component".Code where("Statutory Type" = filter(TDS | None), "Calculation Type" = const(Fixed));
            trigger OnValidate()
            var
                SalaryComponent: Record "Salary Component";
                PayrollVariableEntryLine: Record "Payroll Variable Entry Line";
            begin
                if SalaryComponent.Get("Componant Code") then
                    Description := SalaryComponent.Description;

                // New record
                if xRec."Componant Code" = '' then
                    exit;

                // Same component selected again
                if xRec."Componant Code" = "Componant Code" then
                    exit;

                PayrollVariableEntryLine.SetRange(Code, "Salary Cycle Code");
                PayrollVariableEntryLine.SetRange("Componant Code", xRec."Componant Code");

                if PayrollVariableEntryLine.FindFirst() then begin
                    if not Confirm(
                        'The Salary Component has been changed. Existing Payroll Variable Entry Lines for component %1 will be deleted. Do you want to continue?',
                        false,
                        xRec."Componant Code")
                    then
                        Error('Operation cancelled.');

                    PayrollVariableEntryLine.DeleteAll();
                end;
            end;
        }
        field(14; Description; Text[100])
        {
            Editable = false;
        }

    }

    keys
    {
        key(PK; "Salary Cycle Code", "Componant Code") { Clustered = true; }

    }

    trigger OnDelete()
    var
        PayrollVariavleEntryLine: Record "Payroll Variable Entry Line";
    begin
        // ❌ Block delete if Posted
        if Status = Status::Posted then
            Error('Cannot delete a posted record');

        // ✅ Filter related lines
        PayrollVariavleEntryLine.SetRange(Code, "Salary Cycle Code");
        PayrollVariavleEntryLine.SetRange("Componant Code", "Componant Code");

        // ✅ Ask user confirmation BEFORE deleting lines
        if PayrollVariavleEntryLine.FindFirst() then begin
            if not Confirm(
                'Related line records will also be deleted. Do you want to continue?',
                false)
            then
                Error('Deletion cancelled by user.');

            // ✅ Delete lines after confirmation
            PayrollVariavleEntryLine.DeleteAll();
        end;
    end;


}