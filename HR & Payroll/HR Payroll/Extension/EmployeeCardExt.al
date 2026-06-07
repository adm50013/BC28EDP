pageextension 33066359 EmployeeCardExt extends "Employee Card"
{
    layout
    {
        addlast(General)
        {
            group(Payroll1)
            {
                field("HR Group Code"; Rec."HR Group Code") { ApplicationArea = all; }
                field("Payroll Group Code"; Rec."Payroll Group Code") { ApplicationArea = all; }
                field("Leave Group Code"; Rec."Leave Group Code") { ApplicationArea = all; }
                field("PF Applicable"; Rec."PF Applicable") { ApplicationArea = all; }
                field("ESI Applicable"; Rec."ESI Applicable") { ApplicationArea = all; }
                field("PF Override"; Rec."PF Override") { ApplicationArea = all; }
                field("VPF %"; Rec."VPF %") { ApplicationArea = all; }
                field("PF Base Limit"; Rec."PF Base Limit") { ApplicationArea = all; }
                field("UAN No."; Rec."UAN No.") { ApplicationArea = all; }
                field("PAN No."; Rec."PAN No.") { ApplicationArea = all; }
                field("Designation Code"; Rec."Designation Code") { ApplicationArea = all; }

            }

        }
        addafter("Bank Account No.")
        {
            field("Payment Method"; Rec."Payment Method") { ApplicationArea = all; }
            field("IFSC Code"; Rec."IFSC Code") { ApplicationArea = all; }
        }
    }
    actions
    {
        addlast(processing)

        {
            action("Employee Compensation")
            {
                Caption = 'Employee Compensation';
                ApplicationArea = All;

                RunObject = page "Employee Pay Structure List";
                RunPageLink = "Employee No." = FIELD("No.");
            }

            action("Shift Assignment")
            {
                Caption = 'Employee Shift Assignment';
                Image = Process;
                ApplicationArea = All;

                trigger OnAction()
                var

                    EmpShiftAssignmentRec: Record "Employee Shift Assignment";
                begin
                    EmpShiftAssignmentRec.Reset();
                    EmpShiftAssignmentRec.SetRange("Employee No.", Rec."No.");

                    Page.RunModal(33066393, EmpShiftAssignmentRec);

                end;
            }

        }
    }
    var
        emp: page "Employee Card";
}