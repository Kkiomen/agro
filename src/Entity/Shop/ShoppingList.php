<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Customer\Customer;
use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;

/** Zapisana lista zakupowa, np. "Stale na polke" albo lista mechanika dla jego klienta i auta. */
#[ORM\Entity]
#[ORM\Table(name: 'app_shopping_list')]
class ShoppingList
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Customer::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Customer $customer;

    #[ORM\Column(length: 120)]
    private string $name;

    /** Klient warsztatu, dla ktorego jest lista (null = lista wlasna). */
    #[ORM\Column(name: 'client_name', length: 120, nullable: true)]
    private ?string $clientName = null;

    /** Auto albo maszyna klienta - dowolny opis, np. "Zetor 7211, 1988". */
    #[ORM\Column(length: 120, nullable: true)]
    private ?string $vehicle = null;

    /** @var Collection<int, ShoppingListItem> */
    #[ORM\OneToMany(targetEntity: ShoppingListItem::class, mappedBy: 'list', cascade: ['persist'], orphanRemoval: true)]
    #[ORM\OrderBy(['id' => 'ASC'])]
    private Collection $items;

    #[ORM\Column(name: 'updated_at', type: 'datetime_immutable')]
    private \DateTimeImmutable $updatedAt;

    public function __construct(Customer $customer, string $name)
    {
        $this->customer = $customer;
        $this->name = $name;
        $this->items = new ArrayCollection();
        $this->updatedAt = new \DateTimeImmutable();
    }

    public function getId(): ?int { return $this->id; }
    public function getCustomer(): Customer { return $this->customer; }
    public function getName(): string { return $this->name; }
    public function setName(string $name): void { $this->name = $name; $this->touch(); }
    public function getClientName(): ?string { return $this->clientName; }
    public function getVehicle(): ?string { return $this->vehicle; }

    public function assignTo(?string $clientName, ?string $vehicle): void
    {
        $this->clientName = self::clean($clientName);
        $this->vehicle = self::clean($vehicle);
        $this->touch();
    }

    /** Nazwa dla listy bez wlasnej nazwy: "Nowak – MTZ 82". */
    public static function nameFor(?string $clientName, ?string $vehicle, string $fallback): string
    {
        $parts = array_filter([self::clean($clientName), self::clean($vehicle)]);

        return [] !== $parts ? mb_substr(implode(' – ', $parts), 0, 120) : $fallback;
    }

    private static function clean(?string $value): ?string
    {
        $value = mb_substr(trim((string) $value), 0, 120);

        return '' !== $value ? $value : null;
    }

    /** @return Collection<int, ShoppingListItem> */
    public function getItems(): Collection { return $this->items; }
    public function getUpdatedAt(): \DateTimeImmutable { return $this->updatedAt; }
    public function touch(): void { $this->updatedAt = new \DateTimeImmutable(); }

    public function addProduct(\App\Entity\Product\Product $product, int $quantity): void
    {
        foreach ($this->items as $item) {
            if ($item->getProduct() === $product) {
                $item->setQuantity($item->getQuantity() + $quantity);
                $this->touch();

                return;
            }
        }
        $item = new ShoppingListItem($this, $product, $quantity);
        $this->items->add($item);
        $this->touch();
    }

    public function removeItem(ShoppingListItem $item): void { $this->items->removeElement($item); $this->touch(); }
}
