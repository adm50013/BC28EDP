page 33066122 "Deploy Asset Card"
{
    PageType = Card;
    SourceTable = "Asset Deployment";
    ApplicationArea = All;
    Caption = 'Deploy Asset';

    layout
    {
        area(content)
        {
            group(General)
            {
                field("FA No."; Rec."FA No.") { Editable = false; }
                field("Item No."; Rec."Item No.") { Editable = false; }
                field(Description; Rec.Description) { Editable = false; }
                field("Indent No"; Rec."Indent No") { Editable = false; }
                field("Issue No"; Rec."Issue No") { Editable = false; }
                field("Assigned To"; Rec."Assigned To") { Editable = false; }
                field(Department; Rec.Department) { Editable = false; }
            }

            group(Location)
            {
                field("Building"; Rec."Building") { }
                field("Floor"; Rec."Floor") { }
                field("Room"; Rec."Room") { }
                field(Remarks; Rec.Remarks) { }
            }

            group(DeviceInfo)
            {
                field("Serial No."; Rec."Serial No.") { }
                field("Model No."; Rec."Model No.") { }
                field("IP Address"; Rec."IP Address") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action("Confirm Deployment")
            {
                ApplicationArea = All;
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;
                trigger OnAction()
                var
                    Movement: Record "Asset Movement Ledger";
                    AssetAssignment: Record "Asset Assignment";
                    //    MaterialIssueCU: Codeunit "Material Issue CU";
                    AssetLifecycleMng: Codeunit "Asset Lifecycle Mgt";
                begin
                    // 🔥 Validation
                    Rec.TestField("FA No.");
                    Rec.TestField("Building");

                    // 🔹 Insert if new
                    if Rec."Entry No." = 0 then begin
                        Rec.Init();
                        Rec."Installed Date" := Today();
                        Rec.Status := Rec.Status::Active;
                        Rec."Deployment Status" := Rec."Deployment Status"::Deployed;
                        Rec.Insert();
                    end else begin
                        Rec."Installed Date" := Today();
                        Rec."Deployment Status" := Rec."Deployment Status"::Deployed;
                        Rec.Validate("Deployment Status");
                        Rec.Modify();
                    end;
                    // 🔥 Movement created HERE
                    // AssetLifecycleMng.InsertMovement(
                    //     Rec,
                    //     Rec."Building",
                    //     Rec."Floor",
                    //     Rec."Room",
                    //     Rec."Assigned To",
                    //     Movement."Movement Type"::Deployment
                    // );
                    // Deployment Status Change
                    // AssetAssignment.Reset();
                    // AssetAssignment.SetRange("FA No.", rec."FA No.");
                    // if AssetAssignment.FindFirst() then begin
                    //     AssetAssignment."Deployment Status" := AssetAssignment."Deployment Status"::Deployed;
                    //     AssetAssignment.Modify();
                    // end;

                    Message('Asset deployed successfully.');
                    CurrPage.Close();


                end;
            }
        }
    }
}