page 33066419 "Payroll Variable Ledger Entry"
{
    PageType = List;
    SourceTable = "Payroll Variable Ledger Entry";
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;
    Caption = 'Payroll Variable Ledger Entries';

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Salary Cycle Code"; Rec."Salary Cycle Code")
                {
                    ApplicationArea = All;
                }
                field("Employee No."; Rec."Employee No.")
                {
                    ApplicationArea = All;
                }
                // field("Employee Name"; Rec."Employee Name")
                // {
                //     ApplicationArea = All;
                // }
                field("Component Code"; Rec."Component Code")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
                field(Type; Rec.Type)
                {
                    ApplicationArea = All;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                }
                field(Month; Rec.Month)
                {
                    ApplicationArea = All;
                }
                field(Year; Rec.Year)
                {
                    ApplicationArea = All;
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(EmployeeCard)
            {
                Caption = 'Employee Card';
                Image = Employee;

                trigger OnAction()
                var
                    EmployeeRec: Record Employee;
                begin
                    EmployeeRec.Get(Rec."Employee No.");
                    Page.Run(Page::"Employee Card", EmployeeRec);
                end;
            }
        }
    }
}