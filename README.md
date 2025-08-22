# devcontainer_port_block

Deterministic port block allocator for the dynamic/private range (49152–65535).
Block size = 2^bitlength, where bitlength ∈ [3, 7] (8 .. 128 ports).

## Usage:

`ruby port_block.rb <project_id> [-l <bitlength>] [-ns <namespace>]`

## Examples:

```
ruby port_block.rb my-rails-app
ruby port_block.rb api-service -l 7 -ns acme
ruby port_block.rb front-end -ns acme
```
