tableextension 50100 "PTE_A Item Ext. App1" extends Item
{
    fields
    {
        field(50100; "PTE_A External Item No."; Text[30])
        {
            Caption = 'External Item No.';
            DataClassification = CustomerContent;
        }
    }
}
