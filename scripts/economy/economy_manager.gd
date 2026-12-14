extends Node

var balances: Dictionary = {"heartlight": 0}
var applied_transactions: Dictionary = {}

func apply_transaction(transaction_id: String, deltas: Dictionary) -> bool:
	if transaction_id.is_empty() or applied_transactions.has(transaction_id):
		return false
	for resource in deltas:
		if int(balances.get(resource, 0)) + int(deltas[resource]) < 0:
			return false
	for resource in deltas:
		balances[resource] = int(balances.get(resource, 0)) + int(deltas[resource])
	applied_transactions[transaction_id] = true
	return true

func get_balance(resource: String) -> int:
	return int(balances.get(resource, 0))
