page 33066393 "Employee Shift Assignment"
{
    PageType = List;
    SourceTable = "Employee Shift Assignment";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Employee No."; Rec."Employee No.") { Editable = false; }
                field("Default Shift"; Rec."Default Shift") { Editable = false; }
                field("From Date"; Rec."From Date") { }
                field("To Date"; Rec."To Date") { }
                field("Shift Code"; Rec."Shift Code") { }
            }
        }
    }
}