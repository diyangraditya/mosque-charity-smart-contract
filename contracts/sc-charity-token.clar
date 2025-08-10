;; sc-charity-token.clar
;; A SIP-010 compliant fungible token for mosque charity donations.
;; This contract allows for transparent minting and transfer of tokens.

;; --- Trait Implementation ---
;; This line declares that our token will follow the standard rules for fungible tokens.
(impl-trait 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.sip-010-trait-ft-standard.sip-010-trait)

;; --- Token Definition ---
;; Defines the name of our fungible token.
(define-fungible-token mosque-charity-token)

;; --- Constants ---
(define-constant contract-owner tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-TOKEN-OWNER (err u101))
(define-constant ERR-NOT-AUTHORIZED (err u102))

;; --- Data Variables ---
;; This variable will keep track of the total supply of the token.
(define-data-var total-supply uint u0)

;; --- Token Metadata (as required by SIP-010) ---
(define-read-only (get-name)
  (ok "annisa-mosque-token")
)

(define-read-only (get-symbol)
  (ok "ANS")
)

(define-read-only (get-decimals)
  (ok u4) ;; 4 decimal places, so 1 token = 10,000 of the smallest unit.
)

(define-read-only (get-token-uri)
  ;; This should point to a JSON file with more details, like the token logo.
  (ok (some u"https://workshop.blockdev.id/token.json"))
)

;; --- Balance and Supply Functions (as required by SIP-010) ---
(define-read-only (get-balance (account principal))
  ;; Returns the token balance of a specific account.
  (ok (ft-get-balance mosque-charity-token account))
)

(define-read-only (get-total-supply)
  ;; Returns the total number of tokens that have been minted.
  (ok (var-get total-supply))
)

;; --- Public Functions ---

;; TRANSFER (Required by SIP-010)
;; Allows any user to send their tokens to another address.
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    ;; Ensure the sender is the one authorizing this transaction.
    (asserts! (is-eq tx-sender sender) ERR-NOT-TOKEN-OWNER)
    
    ;; Attempt the transfer. The `ft-transfer?` function handles all the balance checks.
    ;; If the sender doesn't have enough tokens, it will fail automatically.
    (match (ft-transfer? mosque-charity-token amount sender recipient)
      response (ok response)
      error (err error)
    )
  )
)

;; MINT (Owner-only)
;; Creates new tokens and sends them to a specified recipient.
;; This is how the initial supply is created for the charity.
(define-public (mint (amount uint) (recipient principal))
  (begin
    ;; Only the contract owner (the deployer) can call this function.
    (asserts! (is-eq tx-sender contract-owner) ERR-OWNER-ONLY)
    
    ;; Create the new tokens and assign them to the recipient.
    (match (ft-mint? mosque-charity-token amount recipient)
      response (begin
        ;; If minting is successful, update the total supply.
        (var-set total-supply (+ (var-get total-supply) amount))
        (ok response)
      )
      error (err error)
    )
  )
)

;; BURN (Owner-only)
;; Destroys tokens. This can be useful for managing supply.
(define-public (burn (amount uint) (owner principal))
    (begin
        ;; Only the contract owner can burn tokens from their own wallet.
        (asserts! (is-eq tx-sender contract-owner) ERR-OWNER-ONLY)
        (asserts! (is-eq tx-sender owner) ERR-NOT-AUTHORIZED)

        ;; Destroy the tokens.
        (match (ft-burn? mosque-charity-token amount owner)
            response (begin
                ;; If burning is successful, update the total supply.
                (var-set total-supply (- (var-get total-supply) amount))
                (ok response)
            )
            error (err error)
        )
    )
)