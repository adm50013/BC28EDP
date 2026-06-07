page 33066383 "Shift Master List"
{
    PageType = List;
    SourceTable = "Shift Master";
    Caption = 'Shift Master List';
    ApplicationArea = All;
    CardPageId = "Shift Master Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code") { }
                field("Description"; Rec."Description") { }
                field("Start Time"; Rec."Start Time") { }
                field("End Time"; Rec."End Time") { }
                field("Working Hours"; Rec."Working Hours") { }
            }
        }
    }
}