import SwiftUI
import UIKit

struct CartOrdersView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showCheckout = false
    @State private var placedOrder: PhysicalOrder?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    cartSection
                    ordersSection
                }
                .padding(18)
            }
            .navigationTitle("Cart & Orders")
            .sheet(isPresented: $showCheckout) {
                CheckoutView { order in
                    showCheckout = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        placedOrder = order
                    }
                }
                .environmentObject(store)
            }
            .sheet(item: $placedOrder) { order in
                OrderConfirmationView(order: order)
                    .environmentObject(store)
            }
        }
        .kpScreen()
    }

    private var cartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Shopping Cart",
                subtitle: "Physical 3D prints, handmade crafts, and print-on-demand merch only."
            )
            if store.cart.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "cart",
                        title: "Your cart is empty",
                        message: "Add a physical product from Market or Design Studio. Custom content stays in Ask & Request."
                    )
                    .frame(maxWidth: .infinity)
                }
            } else {
                ForEach(store.cart) { item in
                    cartRow(item)
                }
                GlassCard {
                    HStack {
                        Text("Total")
                            .font(.headline)
                        Spacer()
                        Text(store.cartTotal.currencyString)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(KPTheme.gold)
                    }
                }
                Button("Checkout physical order") {
                    showCheckout = true
                    Haptics.light()
                }
                .buttonStyle(GoldButtonStyle())
            }
        }
    }

    private func cartRow(_ item: CartItem) -> some View {
        GlassCard {
            HStack(alignment: .top, spacing: 12) {
                Group {
                    if item.mockupFileName != nil {
                        StoredImageView(fileName: item.mockupFileName)
                    } else {
                        ProductMockupView(product: item.productBase, swatch: item.color, compact: true)
                    }
                }
                .frame(width: 78, height: 78)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.headline)
                        .foregroundStyle(KPTheme.textPrimary)
                    Text("\(item.productBase.name) · \(item.color.name) · \(item.size)")
                        .font(.caption)
                        .foregroundStyle(KPTheme.textSecondary)
                    Text(item.unitPrice.currencyString)
                        .foregroundStyle(KPTheme.gold)
                    HStack {
                        Button {
                            store.updateQuantity(for: item, quantity: item.quantity - 1)
                            Haptics.selection()
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        Text("\(item.quantity)")
                            .font(.headline)
                            .frame(minWidth: 24)
                        Button {
                            store.updateQuantity(for: item, quantity: item.quantity + 1)
                            Haptics.selection()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                        }
                        Spacer()
                        Button("Remove", role: .destructive) {
                            store.removeFromCart(item)
                        }
                        .font(.caption)
                    }
                    .foregroundStyle(KPTheme.gold)
                }
            }
        }
    }

    private var ordersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Orders", subtitle: "Track physical orders placed on this device.")
            if store.orders.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "shippingbox",
                        title: "No orders yet",
                        message: "After you place a physical order, its reference code and status will appear here."
                    )
                    .frame(maxWidth: .infinity)
                }
            } else {
                ForEach(store.orders) { order in
                    NavigationLink {
                        OrderDetailView(orderID: order.id)
                    } label: {
                        orderRow(order)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func orderRow(_ order: PhysicalOrder) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(order.reference)
                        .font(.headline)
                        .foregroundStyle(KPTheme.gold)
                    Spacer()
                    StatusChip(text: order.status.rawValue)
                }
                Text("\(order.items.count) item\(order.items.count == 1 ? "" : "s") · \(order.total.currencyString)")
                    .foregroundStyle(KPTheme.textSecondary)
                if !order.trackingNumber.isEmpty {
                    Text("Tracking: \(order.trackingNumber)")
                        .font(.caption)
                        .foregroundStyle(KPTheme.ice)
                }
            }
        }
    }
}

struct CheckoutView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    var onPlaced: (PhysicalOrder) -> Void

    @State private var address = ShippingAddress()

    var body: some View {
        NavigationStack {
            Form {
                Section("Shipping address") {
                    TextField("Full name", text: $address.fullName)
                    TextField("Address line 1", text: $address.line1)
                    TextField("Address line 2", text: $address.line2)
                    TextField("City", text: $address.city)
                    TextField("State", text: $address.state)
                    TextField("Postal code", text: $address.postalCode)
                    TextField("Country", text: $address.country)
                    TextField("Phone", text: $address.phone)
                        .keyboardType(.phonePad)
                }
                Section("Physical goods payment") {
                    Text("This checkout is only for physical print-on-demand items and physical 3D prints. After you place the order, send payment using Katie’s Venmo, Chime, or X Money handle and include the order reference.")
                        .font(.footnote)
                    Text("Total \(store.cartTotal.currencyString)")
                        .font(.headline)
                }
            }
            .scrollContentBackground(.hidden)
            .background(KPTheme.obsidian)
            .navigationTitle("Checkout")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Place Order") {
                        if let order = store.placeOrder(address: address) {
                            onPlaced(order)
                        }
                    }
                    .disabled(!address.isComplete || store.cart.isEmpty)
                }
            }
            .onAppear {
                if let last = store.lastAddress {
                    address = last
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct OrderConfirmationView: View {
    @Environment(\.dismiss) private var dismiss
    let order: PhysicalOrder

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Order placed")
                                .font(.title2.weight(.bold))
                            Text(order.reference)
                                .font(.largeTitle.weight(.heavy))
                                .foregroundStyle(KPTheme.gold)
                            Text("Status: \(order.status.rawValue)")
                            Text("Total \(order.total.currencyString)")
                                .foregroundStyle(KPTheme.gold)
                        }
                    }
                    PaymentInstructionsView(order: order)
                    GlassCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ship to")
                                .font(.headline)
                            Text(order.address.formatted)
                                .foregroundStyle(KPTheme.textSecondary)
                        }
                    }
                }
                .padding(18)
            }
            .navigationTitle("Payment")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .kpScreen()
        }
    }
}

struct OrderDetailView: View {
    @EnvironmentObject private var store: AppStore
    let orderID: UUID

    private var order: PhysicalOrder? {
        store.orders.first(where: { $0.id == orderID })
    }

    var body: some View {
        ScrollView {
            if let order {
                VStack(alignment: .leading, spacing: 16) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(order.reference)
                                .font(.largeTitle.weight(.bold))
                                .foregroundStyle(KPTheme.gold)
                            StatusChip(text: order.status.rawValue)
                            Text(order.total.currencyString)
                            Text(order.createdAt.formatted(date: .abbreviated, time: .shortened))
                                .foregroundStyle(KPTheme.textMuted)
                            if !order.trackingNumber.isEmpty {
                                Text("Tracking: \(order.trackingNumber)")
                            }
                        }
                    }
                    ForEach(order.items) { item in
                        GlassCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title).font(.headline)
                                Text("\(item.productBase.name) · \(item.color.name) · \(item.size) · ×\(item.quantity)")
                                    .foregroundStyle(KPTheme.textSecondary)
                            }
                        }
                    }
                    if order.status == .awaitingPayment {
                        PaymentInstructionsView(order: order)
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ship to").font(.headline)
                            Text(order.address.formatted)
                                .foregroundStyle(KPTheme.textSecondary)
                        }
                    }
                }
                .padding(18)
            }
        }
        .navigationTitle("Order")
        .kpScreen()
    }
}

struct PaymentInstructionsView: View {
    let order: PhysicalOrder
    @State private var copiedHandle: String?

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Pay for this physical order")
                    .font(.headline)
                    .foregroundStyle(KPTheme.textPrimary)
                Text("Send \(order.total.currencyString) and include reference \(order.reference) in the payment note.")
                    .font(.subheadline)
                    .foregroundStyle(KPTheme.textSecondary)

                ForEach(PaymentHandle.allCases) { method in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(method.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(KPTheme.gold)
                        Text(method.handle)
                            .font(.title3.monospaced())
                            .foregroundStyle(KPTheme.textPrimary)
                        HStack {
                            Button(copiedHandle == method.handle ? "Copied" : "Copy handle") {
                                UIPasteboard.general.string = method.handle
                                copiedHandle = method.handle
                                Haptics.success()
                            }
                            .buttonStyle(GoldButtonStyle(filled: false))
                            if let url = method.deepLink {
                                Link("Open Venmo", destination: url)
                                    .buttonStyle(GoldButtonStyle())
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
