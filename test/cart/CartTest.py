import datetime

from test.phptest import PhpTest

class CartTest(PhpTest):
    def __init__(self):
        super(CartTest, self).__init__('cart')

    def _Invoke(self, context):

        dateTime = datetime.datetime(2021, 2, 11, 16, 6, 51)
        self.SetCurrentTime(dateTime)

        sessionUuid = '6091d54e63934e0c9a4d2574e95d3c5e'
        self.PrepareSessionUuid(sessionUuid)
        self.Home()

        self.ApplyCoupon(
            discountCoupon='',
            subDirectory='invalidcoupon'
        )

        # try to remove unknown item from the non-existing cart
        self.RemoveFromCart(
            cartItemUuid='481959b7c7f14b8ebe03dc2e45aca287',
            subDirectory='remove-unknown'
        )

        # test cart item removal
        cartItemUuid='cbc1a74cf05c4749bab09b03799c6392'
        self.AddToCart(
            productUuid=self.productUuid['workstationkey'],
            quantity=3,
            newCartUuid='4a8fdc0ae5c74cd097282324dacdd9c7',
            cartItemUuid=cartItemUuid,
            subDirectory='add'
        )
        self.RemoveFromCart(
            cartItemUuid=cartItemUuid,
            subDirectory='remove'
        )

        self.ExpiredCoupon()

    def ExpiredCoupon(self):

        self.Login(
            user='obchod@sofe.cz',
            password='info@activitymon.com',
            subDirectory='expiredcoupon-login'
        )

        self.ApplyCoupon(
            discountCoupon='SOFECZDISTRIBUTOR30',
            subDirectory='expiredcoupon-apply',
            cartItemUuid='bcfec16567cd4f3ab53477884dc3f037'
        )

        self.Logout(
            subDirectory='expiredcoupon-logout'
        )
