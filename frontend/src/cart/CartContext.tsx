import {
  createContext,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from "react";
import type { Product } from "../api/products";

export interface CartItem {
  product: Product;
  quantity: number;
}

interface CartContextValue {
  items: CartItem[];
  itemCount: number;
  total: number;
  add: (product: Product) => void;
  setQuantity: (productId: number, quantity: number) => void;
  remove: (productId: number) => void;
  clear: () => void;
}

const CartContext = createContext<CartContextValue | null>(null);

function readCart(): CartItem[] {
  try {
    const saved: unknown = JSON.parse(localStorage.getItem("spa-cart") ?? "[]");
    if (!Array.isArray(saved)) return [];
    return saved.filter(
      (item): item is CartItem =>
        typeof item === "object" &&
        item !== null &&
        "product" in item &&
        "quantity" in item &&
        typeof item.quantity === "number" &&
        item.quantity > 0,
    );
  } catch {
    return [];
  }
}

export function CartProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<CartItem[]>(readCart);

  useEffect(() => {
    localStorage.setItem("spa-cart", JSON.stringify(items));
  }, [items]);

  const value = useMemo<CartContextValue>(() => ({
    items,
    itemCount: items.reduce((total, item) => total + item.quantity, 0),
    total: items.reduce((total, item) => total + item.product.precio * item.quantity, 0),
    add(product) {
      setItems((current) => {
        const found = current.find((item) => item.product.id === product.id);
        if (!found) return [...current, { product, quantity: 1 }];
        return current.map((item) =>
          item.product.id === product.id
            ? { ...item, product, quantity: Math.min(item.quantity + 1, product.stock, 20) }
            : item,
        );
      });
    },
    setQuantity(productId, quantity) {
      setItems((current) =>
        current
          .map((item) =>
            item.product.id === productId
              ? { ...item, quantity: Math.min(Math.max(1, quantity), item.product.stock, 20) }
              : item,
          )
          .filter((item) => item.product.stock > 0),
      );
    },
    remove(productId) {
      setItems((current) => current.filter((item) => item.product.id !== productId));
    },
    clear() {
      setItems([]);
    },
  }), [items]);

  return <CartContext.Provider value={value}>{children}</CartContext.Provider>;
}

export function useCart(): CartContextValue {
  const context = useContext(CartContext);
  if (!context) throw new Error("useCart debe usarse dentro de CartProvider.");
  return context;
}
