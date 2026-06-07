page 33066126 "Material Issue Card"
{
    PageType = Document;
    SourceTable = "Material Issue Header";
    ApplicationArea = All;
    //InsertAllowed = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("No."; Rec."No.") { Editable = IsEditable; }
                field("Indent No."; Rec."Indent No.") { Editable = IsEditable; }
                field("Issue Date"; Rec."Issue Date") { Editable = IsEditable; }
                field("Issued To"; Rec."Issued To") { Editable = IsEditable; }
                //   field("Location Code"; Rec."Location Code") { }
                field("Department Code"; Rec."Department Code") { Editable = IsEditable; }
                // field("Location Code"; Rec."Location Code") { Editable = IsEditable; }
                field("Status"; Rec."Status") { Editable = false; }
                field(Remarks; Rec.Remarks) { Editable = false; }
            }

            part(Lines; "Material Issue Subpage")
            {
                SubPageLink = "Document No." = FIELD("No.");
                Editable = IsEditable;
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(Post)
            {
                Caption = 'Post';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                var
                    IssueCU: Codeunit "Material Issue Posting Mgt";
                begin
                    IssueCU.PostIssue(Rec);

                end;
            }
        }
    }

    var
        IsEditable: Boolean;

    trigger OnAfterGetRecord()
    begin
        SetEditableState();

    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        IsEditable := true;

    end;

    local procedure SetEditableState()
    begin
        // Allow new record
        if Rec."No." = '' then begin
            IsEditable := true;
            exit;
        end;

        // Lock only when posted
        IsEditable := Rec.Status <> Rec.Status::Posted;
    end;
}