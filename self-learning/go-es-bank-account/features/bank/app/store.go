// Package app coordinates event streams and the account read model.
package app

import (
	"sync"
	"time"

	bank "github.com/natalie-o-perret/go-es-bank-account/features/bank/domain"
	"github.com/natalie-o-perret/go-libs/functionalish/kv"
	"github.com/natalie-o-perret/go-libs/functionalish/result"
	"github.com/natalie-o-perret/go-libs/functionalish/slice"
)

// Transaction is a signed ledger row with its resulting balance.
type Transaction struct {
	At      time.Time
	Amount  bank.Money
	Balance bank.Money
}

// Account is the projected account view.
type Account struct {
	ID           string
	Balance      bank.Money
	Closed       bool
	Transactions []Transaction
}

// AccountSummary is the home-page account view.
type AccountSummary struct {
	ID      string
	Balance bank.Money
	Closed  bool
}

// Commit groups the events emitted atomically by one command.
type Commit struct {
	Stream string
	Events []bank.Event
}

// Execution is the result of a successful command.
type Execution struct {
	Account Account
	Commit  Commit
}

// Store is a process-local event store with an atomically updated read model.
type Store struct {
	// ponytail: one lock is enough for this local kata; split by stream if throughput matters.
	mu       sync.RWMutex
	streams  map[string][]bank.Event
	accounts map[string]Account
	commits  []Commit
}

// NewStore creates an empty volatile store.
func NewStore() *Store {
	return &Store{
		streams:  make(map[string][]bank.Event),
		accounts: make(map[string]Account),
	}
}

// Execute folds history, decides, appends, and projects under one lock.
func (s *Store) Execute(accountID string, command bank.Command) result.Result[Execution, bank.DomainError] {
	s.mu.Lock()
	defer s.mu.Unlock()

	initial := bank.Fold(s.streams[accountID])
	decision := bank.Decide(command, initial)
	if decision.IsErr() {
		return result.Err[Execution, bank.DomainError](decision.UnwrapErr())
	}

	events := append([]bank.Event(nil), decision.Unwrap()...)
	s.streams[accountID] = append(s.streams[accountID], events...)

	account, exists := s.accounts[accountID]
	if !exists {
		account = Account{ID: accountID}
	}
	account = slice.FromSlice(bank.EvolveWithStates(initial, events)).Fold(account, func(account Account, pair bank.EventState) Account {
		account.Balance = pair.State.Balance
		account.Closed = pair.State.Closed
		switch pair.Event.Type {
		case bank.Deposited:
			account.Transactions = prepend(account.Transactions, Transaction{
				At: pair.Event.At, Amount: pair.Event.Amount, Balance: pair.State.Balance,
			})
		case bank.Withdrawn:
			account.Transactions = prepend(account.Transactions, Transaction{
				At: pair.Event.At, Amount: -pair.Event.Amount, Balance: pair.State.Balance,
			})
		case bank.Closed:
		}
		return account
	})
	s.accounts[accountID] = account

	commit := Commit{Stream: "BankAccount-" + accountID, Events: events}
	s.commits = append([]Commit{commit}, s.commits...)
	return result.Ok[Execution, bank.DomainError](Execution{
		Account: copyAccount(account),
		Commit:  copyCommit(commit),
	})
}

// Account returns an account projection. An unseen account is open and empty.
func (s *Store) Account(accountID string) Account {
	s.mu.RLock()
	defer s.mu.RUnlock()
	account, exists := s.accounts[accountID]
	if !exists {
		return Account{ID: accountID}
	}
	return copyAccount(account)
}

// Accounts returns all projected accounts sorted by ID.
func (s *Store) Accounts() []AccountSummary {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return kv.Of(s.accounts).Values().Map(func(account Account) AccountSummary {
		return AccountSummary{
			ID: account.ID, Balance: account.Balance, Closed: account.Closed,
		}
	}).SortBy(func(account AccountSummary) string {
		return account.ID
	}).ToSlice()
}

// Events returns a copy of one account's source-of-truth history.
func (s *Store) Events(accountID string) []bank.Event {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return append([]bank.Event(nil), s.streams[accountID]...)
}

// Commits returns all command commits, newest first.
func (s *Store) Commits() []Commit {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return slice.FromSlice(s.commits).Map(copyCommit).ToSlice()
}

func prepend(items []Transaction, item Transaction) []Transaction {
	result := make([]Transaction, len(items)+1)
	result[0] = item
	copy(result[1:], items)
	return result
}

func copyAccount(account Account) Account {
	account.Transactions = append([]Transaction(nil), account.Transactions...)
	return account
}

func copyCommit(commit Commit) Commit {
	commit.Events = append([]bank.Event(nil), commit.Events...)
	return commit
}
