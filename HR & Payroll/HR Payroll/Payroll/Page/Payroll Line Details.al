page 33066374 "Payroll Line Details"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Payroll Line Detail";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Payroll No."; Rec."Payroll No.")
                {

                }
                field("Salary Cycle Code"; Rec."Salary Cycle Code") { }
                field("Employee No."; Rec."Employee No.") { }
                field("Component Code"; Rec."Component Code") { }

                field(Percentage; Rec.Percentage) { }
                field(Amount; Rec.Amount) { }
                field(Type; Rec.Type) { }
                field("Statutory Type"; Rec."Statutory Type") { }
            }
        }
        area(Factboxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionName)
            {

                trigger OnAction()
                begin

                end;
            }
        }
    }
}