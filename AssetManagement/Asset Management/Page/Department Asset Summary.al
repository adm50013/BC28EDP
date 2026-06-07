
page 33066121 "Department Asset Summary"
{
    PageType = List;
    SourceTable = "Dept Asset Buffer";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Department Asset Summary (Detailed)';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Department; Rec.Department) { }
                field("Item No."; Rec."Item No.") { }
                field(Description; Rec.Description) { }
                field("Total Qty"; Rec."Total Qty") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        LoadData();
    end;

    local procedure LoadData()
    var
        Assign: Record "Asset Assignment";
        Item: Record Item;
    begin
        Rec.DeleteAll();

        Assign.SetRange(Status, Assign.Status::Assigned);

        if Assign.FindSet() then
            repeat
                // 🔹 Group by Department + Item
                if not Rec.Get(Assign.Department, Assign."Item No") then begin
                    Rec.Init();
                    Rec.Department := Assign.Department;
                    Rec."Item No." := Assign."Item No";

                    if Item.Get(Assign."Item No") then
                        Rec.Description := Item.Description;

                    Rec."Total Qty" := 0;
                    Rec.Insert();
                end;

                Rec."Total Qty" += 1;
                Rec.Modify();

            until Assign.Next() = 0;
    end;
}