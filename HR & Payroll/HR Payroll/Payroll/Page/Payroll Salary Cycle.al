page 33066382 "Payroll Salary Cycle"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Payroll Salary Cycle";
    SourceTableView = sorting(Year, "Month No.");
    // Editable = false;
    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Cycle Code"; Rec."Cycle Code")
                {

                }
                field("Payroll Year Code"; Rec."Payroll Year Code") { }
                field("Month No."; Rec."Month No.") { }
                field(Year; Rec.Year) { }
                field("Start Date"; Rec."Start Date") { }
                field("End Date"; Rec."End Date") { }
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