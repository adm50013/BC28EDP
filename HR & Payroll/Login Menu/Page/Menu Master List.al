page 33066409 "Menu Master"
{
    PageType = List;
    SourceTable = "Menu Master";
    ApplicationArea = All;
    UsageCategory = Lists;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                ShowAsTree = true;
                TreeInitialState = CollapseAll;
                IndentationColumn = Rec."Hierarchy Level";
                IndentationControls = "Menu Code";
                field("Menu Code"; Rec."Menu Code") { }
                field("Display Name"; Rec."Display Name") { }
                field(URL; Rec.URL) { }
                field(Icon; Rec.Icon) { }
                field("Hierarchy Level"; Rec."Hierarchy Level") { }
                field("Display Order"; Rec."Display Order") { }
            }
        }

    }
    actions
    {

        area(Processing)
        {
            group(General)
            {

            }
            action("Parent Menu")
            {
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    MenuMasterRec: Record "Menu Master";
                begin
                    MenuMasterRec.Init();
                    Page.RunModal(Page::"Menu Master Card", MenuMasterRec);
                end;
            }
            action("Child Subject")
            {
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    MenuMasterRec: Record "Menu Master";
                begin
                    MenuMasterRec.Init();
                    Page.RunModal(Page::"Child Menu Card", MenuMasterRec);
                end;
            }
        }
    }
}