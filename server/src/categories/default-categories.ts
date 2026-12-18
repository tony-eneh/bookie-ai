import type { TransactionType } from '@prisma/client';

/**
 * Built-in categories shared by every user (userId null, isDefault true).
 * `icon` is an icon NAME (Lucide-style, e.g. 'utensils'); the mobile app maps
 * names, and emoji stored by older rows, to real icons in one place.
 */
export const DEFAULT_CATEGORIES: ReadonlyArray<{
  name: string;
  type: TransactionType;
  icon: string;
}> = [
  { name: 'Food & Dining', type: 'EXPENSE', icon: 'utensils' },
  { name: 'Groceries', type: 'EXPENSE', icon: 'shopping-cart' },
  { name: 'Transport', type: 'EXPENSE', icon: 'car' },
  { name: 'Fuel', type: 'EXPENSE', icon: 'fuel' },
  { name: 'Rent', type: 'EXPENSE', icon: 'house' },
  { name: 'Utilities', type: 'EXPENSE', icon: 'lightbulb' },
  { name: 'Internet', type: 'EXPENSE', icon: 'wifi' },
  { name: 'Mobile/Data', type: 'EXPENSE', icon: 'smartphone' },
  { name: 'Healthcare', type: 'EXPENSE', icon: 'heart-pulse' },
  { name: 'Education', type: 'EXPENSE', icon: 'graduation-cap' },
  { name: 'Shopping', type: 'EXPENSE', icon: 'shopping-bag' },
  { name: 'Entertainment', type: 'EXPENSE', icon: 'clapperboard' },
  { name: 'Subscriptions', type: 'EXPENSE', icon: 'tv' },
  { name: 'Savings', type: 'EXPENSE', icon: 'piggy-bank' },
  { name: 'Debt Repayment', type: 'EXPENSE', icon: 'credit-card' },
  { name: 'Gifts/Donations', type: 'EXPENSE', icon: 'gift' },
  { name: 'Family Support', type: 'EXPENSE', icon: 'users' },
  { name: 'Business Expense', type: 'EXPENSE', icon: 'briefcase' },
  { name: 'Travel', type: 'EXPENSE', icon: 'plane' },
  { name: 'Miscellaneous', type: 'EXPENSE', icon: 'package' },
  { name: 'Salary', type: 'INCOME', icon: 'banknote' },
  { name: 'Freelance', type: 'INCOME', icon: 'laptop' },
  { name: 'Business Income', type: 'INCOME', icon: 'building' },
  { name: 'Gift Received', type: 'INCOME', icon: 'hand-heart' },
  { name: 'Refund', type: 'INCOME', icon: 'undo' },
  { name: 'Loan Received', type: 'INCOME', icon: 'landmark' },
  { name: 'Repayment Received', type: 'INCOME', icon: 'handshake' },
  { name: 'Investment Income', type: 'INCOME', icon: 'trending-up' },
  { name: 'Miscellaneous Income', type: 'INCOME', icon: 'circle-plus' },
  { name: 'Internal Transfer', type: 'TRANSFER', icon: 'repeat' },
  { name: 'Savings Transfer', type: 'TRANSFER', icon: 'piggy-bank' },
  { name: 'Wallet Funding', type: 'TRANSFER', icon: 'wallet' },
  { name: 'Bank Transfer', type: 'TRANSFER', icon: 'building-2' },
];
