<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Customer\Customer;
use Doctrine\ORM\Mapping as ORM;

/** Zapytanie "nie wiem, co zamowic" - zdjecie czesci/tabliczki, maszyna i kontakt. */
#[ORM\Entity]
#[ORM\Table(name: 'app_part_inquiry')]
#[ORM\Index(name: 'app_part_inquiry_status', columns: ['status'])]
class PartInquiry
{
    public const STATUS_NEW = 'new';
    public const STATUS_IN_PROGRESS = 'in_progress';
    public const STATUS_DONE = 'done';

    public const STATUSES = [self::STATUS_NEW => 'Nowe', self::STATUS_IN_PROGRESS => 'W trakcie', self::STATUS_DONE => 'Zamknięte'];

    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 120)]
    private string $name;

    #[ORM\Column(length: 30)]
    private string $phone;

    #[ORM\Column(length: 180, nullable: true)]
    private ?string $email = null;

    #[ORM\Column(length: 160)]
    private string $machine;

    #[ORM\Column(type: 'text')]
    private string $message;

    /** @var list<string> sciezki zdjec wzgledem katalogu var/inquiries */
    #[ORM\Column(type: 'json')]
    private array $photos = [];

    #[ORM\ManyToOne(targetEntity: Customer::class)]
    #[ORM\JoinColumn(nullable: true, onDelete: 'SET NULL')]
    private ?Customer $customer = null;

    #[ORM\Column(length: 20)]
    private string $status = self::STATUS_NEW;

    #[ORM\Column(name: 'staff_note', type: 'text', nullable: true)]
    private ?string $staffNote = null;

    #[ORM\Column(name: 'created_at', type: 'datetime_immutable')]
    private \DateTimeImmutable $createdAt;

    public function __construct(string $name, string $phone, string $machine, string $message)
    {
        $this->name = $name;
        $this->phone = $phone;
        $this->machine = $machine;
        $this->message = $message;
        $this->createdAt = new \DateTimeImmutable();
    }

    public function getId(): ?int { return $this->id; }
    public function getName(): string { return $this->name; }
    public function getPhone(): string { return $this->phone; }
    public function getEmail(): ?string { return $this->email; }
    public function setEmail(?string $email): void { $this->email = $email ?: null; }
    public function getMachine(): string { return $this->machine; }
    public function getMessage(): string { return $this->message; }
    /** @return list<string> */
    public function getPhotos(): array { return $this->photos; }
    /** @param list<string> $photos */
    public function setPhotos(array $photos): void { $this->photos = array_values($photos); }
    public function getCustomer(): ?Customer { return $this->customer; }
    public function setCustomer(?Customer $customer): void { $this->customer = $customer; }
    public function getStatus(): string { return $this->status; }
    public function getStatusLabel(): string { return self::STATUSES[$this->status] ?? $this->status; }
    public function setStatus(string $status): void { $this->status = isset(self::STATUSES[$status]) ? $status : self::STATUS_NEW; }
    public function getStaffNote(): ?string { return $this->staffNote; }
    public function setStaffNote(?string $note): void { $this->staffNote = $note ?: null; }
    public function getCreatedAt(): \DateTimeImmutable { return $this->createdAt; }
}
