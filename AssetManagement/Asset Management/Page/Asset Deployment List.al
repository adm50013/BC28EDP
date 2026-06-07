page 33066113 "Asset Deployment List"
{
    PageType = List;
    SourceTable = "Asset Deployment";
    ApplicationArea = All;
    UsageCategory = Lists;

    //Editable = false;
    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("FA No."; Rec."FA No.") { }
                field("Item No."; Rec."Item No.") { }
                field("Description"; Rec."Description") { }
                // field("Indent No"; Rec."Indent No") { }
                // field("Issue No"; Rec."Issue No") { }
                field("Assigned To"; Rec."Assigned To") { }
                field(Department; Rec.Department) { }
                field("Building"; Rec."Building") { }
                field(Floor; Rec.Floor) { }
                field("Room"; Rec."Room") { }
                field("Rack No."; Rec."Rack No.") { }
                field("Serial No."; Rec."Serial No.") { }
                field("Installed Date"; Rec."Installed Date") { }
                field("Approval Date"; Rec."Approval Date") { }
                field("Deployment Status"; Rec."Deployment Status") { Editable = false; }
                field("Status"; Rec."Status") { Editable = false; }
                field("Approval Status"; Rec."Approval Status") { Editable = false; }

            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Return Asset")
            {
                ApplicationArea = All;
                Image = Return;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;

                trigger OnAction()
                var
                    ConfirmMsg: Boolean;
                    // MaterialIssue: Codeunit "Material Issue CU";
                    AssetLifeycleMng: Codeunit "Asset Lifecycle Mgt";
                begin
                    ConfirmMsg := Confirm('Are you sure you want to return this asset?', false);

                    if not ConfirmMsg then
                        exit;

                    //  MaterialIssue.ReturnAsset(Rec);
                    //     AssetLifeycleMng.ReturnAsset(Rec);

                    Message('Asset returned successfully.');
                end;
            }
            action("Asset Transfer")
            {
                ApplicationArea = All;
                Image = Return;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;
                trigger OnAction()

                begin
                    Page.RunModal(Page::"Asset Transfer Card", Rec);
                end;

            }
        }

    }
    // trigger OnOpenPage()
    // begin
    //     Rec.SetRange("Deployment Status", Rec."Deployment Status"::Deployed);
    // end;
}