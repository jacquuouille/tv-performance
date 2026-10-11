   #!/bin/bash
   export BQ_CLIENT_EMAIL=$(jq -r .client_email ~/Downloads/tv-performance-92eef05efb7a.json)
   export BQ_PRIVATE_KEY=$(jq -r .private_key ~/Downloads/tv-performance-92eef05efb7a.json)
   evidence dev